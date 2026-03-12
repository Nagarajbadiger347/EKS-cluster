data "aws_iam_policy_document" "agent_trust" {
  statement {
    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]
    principals {
      type = "Federated"
      identifiers = [
        "arn:aws:iam::${var.account_id}:oidc-provider/${local.cluster_oidc_provider_id}"
      ]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.cluster_oidc_provider_id}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.cluster_oidc_provider_id}:sub"
      values   = ["system:serviceaccount:teleport:*"] # Allow entire teleport-namepace 
    }
  }
}

# Required for IAM joining
data "aws_iam_policy_document" "agent_sts" {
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
  name               = "ops-teleport-agent-eks-${var.cluster_name}" #Name convention for potential future assume-role trust
  path               = "/svc/teleport/"
  assume_role_policy = data.aws_iam_policy_document.agent_trust.json
}

resource "aws_iam_role_policy" "agent_sts" {
  name   = "teleport-agent-sts"
  role   = aws_iam_role.teleport_agent.name
  policy = data.aws_iam_policy_document.agent_sts.json
}