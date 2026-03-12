data "aws_caller_identity" "current" {
  count = var.enabled ? 1 : 0
}
data "aws_default_tags" "default_tags" {
  count = var.enabled ? 1 : 0
}
data "aws_region" "current" {
  count = var.enabled ? 1 : 0
}


locals {
  _default_tags   = var.enabled ? data.aws_default_tags.default_tags[0].tags : {}
  _caller_account = var.enabled ? data.aws_caller_identity.current[0].account_id : ""
  _k8s_namespace  = var.enabled ? kubernetes_namespace.this[0].metadata[0].name : ""

  _region       = var.enabled ? data.aws_region.current[0].name : ""
  _eks_role_arn = var.enabled ? aws_iam_role.teleport_agent[0].arn : ""
  tags          = merge(local._default_tags, { "env" : "production" })
  labels        = merge(local.tags, { "source" : "k8s-ops-cluster-apps" })

  # Used to name the release and generated service-account
  # TODO: may want to consider setting the SA explicitly @kclarkey
  helm_release_name = "teleport-kube-agent"
}

data "aws_iam_policy_document" "agent_trust" {
  count = var.enabled ? 1 : 0
  statement {
    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]
    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::${local._caller_account}:oidc-provider/${var.eks_iam_oidc_id}"
      ]
    }
    condition {
      test     = "StringEquals"
      variable = "${var.eks_iam_oidc_id}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "${var.eks_iam_oidc_id}:sub"
      values   = ["system:serviceaccount:${local._k8s_namespace}:${local.helm_release_name}"]
    }
  }
}

# Required for IAM joining
data "aws_iam_policy_document" "agent_sts" {
  count = var.enabled ? 1 : 0
  statement {
    sid = "sts"
    actions = [
      "sts:GetCallerIdentity"
    ]
    resources = ["*"]
    effect    = "Allow"
  }
}

resource "aws_iam_role" "teleport_agent" {
  count              = var.enabled ? 1 : 0
  name               = "ops-teleport-agent-eks-${var.kubernetes_cluster_name}"
  path               = "/svc/teleport/"
  assume_role_policy = data.aws_iam_policy_document.agent_trust[0].json
}

resource "aws_iam_role_policy" "agent_sts" {
  count  = var.enabled ? 1 : 0
  name   = "teleport-agent-sts"
  role   = aws_iam_role.teleport_agent[0].name
  policy = data.aws_iam_policy_document.agent_sts[0].json
}