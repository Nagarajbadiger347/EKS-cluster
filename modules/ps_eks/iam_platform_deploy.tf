resource "aws_iam_role" "platform_deploy" {
  name = "${var.cluster_name}-platform-deploy"

  assume_role_policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Federated": "arn:aws:iam::${var.account_id}:oidc-provider/token.actions.githubusercontent.com"
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
                "StringLike": {
                    "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
                    "token.actions.githubusercontent.com:sub": "repo:ps-ops/eks-helmfiles:*"
                }
            }
        }
    ]
}
EOF
}

resource "aws_iam_policy" "platform_deploy" {
  name        = "${var.cluster_name}-platform-deploy"
  description = "Policy for Platform Deploy Role"

  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": [
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:DescribeParameters"
        ],
        "Resource": "arn:aws:ssm:${var.region}:${var.account_id}:parameter/standard*"
      },
      {
       "Effect": "Allow",
       "Action": [
          "eks:DescribeCluster",
          "eks:UpdateKubeConfig"
      ],
      "Resource": "arn:aws:eks:${var.region}:${var.account_id}:cluster/${var.cluster_name}"
      }
    ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "platform_deploy" {
  role       = aws_iam_role.platform_deploy.name
  policy_arn = aws_iam_policy.platform_deploy.arn
}