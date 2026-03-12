resource "aws_iam_role" "onboarding_secrets_role" {
  count = local.cluster_type == "app" ? 1 : 0
  name  = "${var.cluster_name}-onboarding-secrets-role"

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
        "StringLike": {
          "${local.cluster_oidc_provider_id}:sub" : "system:serviceaccount:*:alertmanager"
        },
        "StringEquals": {
          "${local.cluster_oidc_provider_id}:aud" : "sts.amazonaws.com"
        }
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "onboarding_secrets_role_policy" {
  count       = local.cluster_type == "app" ? 1 : 0
  name        = "${var.cluster_name}-onboarding-secrets-role-policy"
  description = "Provide permissions to read secrets for onboard manager"

  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "secretsmanager:GetSecretValue",
                "secretsmanager:DescribeSecret"
            ],
            "Resource": "arn:aws:secretsmanager:*:${var.account_id}:secret:onboard-manager/*"
        }
    ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "onboarding_secrets_role_policy_attach" {
  count      = local.cluster_type == "app" ? 1 : 0
  role       = aws_iam_role.onboarding_secrets_role[0].name
  policy_arn = aws_iam_policy.onboarding_secrets_role_policy[0].arn
}