resource "aws_iam_role" "external_secrets" {
  count = var.enable_external_secrets == true && var.region == "us-west-2" ? 1 : 0
  name  = "${var.cluster_name}-external-secrets"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "${module.eks_cluster.oidc_provider_arn}"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "${local.cluster_oidc_provider_id}:sub" : "system:serviceaccount:external-secrets-system:external-secrets",
          "${local.cluster_oidc_provider_id}:aud" : "sts.amazonaws.com"
        }
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "external_secrets" {
  count       = var.enable_external_secrets == true && var.region == "us-west-2" ? 1 : 0
  name        = "${var.cluster_name}-external-secrets"
  description = "Allow AWS Secrets Manager access for external-secrets operator"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action" : [
        "secretsmanager:ListSecrets",
        "secretsmanager:BatchGetSecretValue"
      ],
      "Effect" : "Allow",
      "Resource" : "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "secretsmanager:GetResourcePolicy",
        "secretsmanager:GetSecretValue",
        "secretsmanager:DescribeSecret",
        "secretsmanager:ListSecretVersionIds"
      ],
      "Resource": [
        "arn:aws:secretsmanager:${var.region}:${var.ops_tooling_account_id}:secret:argocd/*",
        "arn:aws:secretsmanager:${var.region}:${var.account_id}:secret:*"
      ]
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "external_secrets" {
  count      = var.enable_external_secrets == true && var.region == "us-west-2" ? 1 : 0
  role       = aws_iam_role.external_secrets[0].name
  policy_arn = aws_iam_policy.external_secrets[0].arn
}
