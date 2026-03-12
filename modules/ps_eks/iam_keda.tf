resource "aws_iam_role" "cluster_keda_role" {
  name = "${var.cluster_name}-keda-role"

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
          "${local.cluster_oidc_provider_id}:sub" : "system:serviceaccount:ps-system:keda-operator",
          "${local.cluster_oidc_provider_id}:aud" : "sts.amazonaws.com"
        }
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "keda_role_policy" {
  name        = "${var.cluster_name}-keda-role-policy"
  description = "Provide permissions to KEDA inside of the environment"

  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [{
        "Effect": "Allow",
        "Action": "sqs:GetQueueAttributes",
        "Resource": "arn:aws:sqs:${var.region}:${var.account_id}:*"
    }]
}
EOF
}

resource "aws_iam_role_policy_attachment" "keda_role_policy_attachment" {
  role       = aws_iam_role.cluster_keda_role.name
  policy_arn = aws_iam_policy.keda_role_policy.arn
}
