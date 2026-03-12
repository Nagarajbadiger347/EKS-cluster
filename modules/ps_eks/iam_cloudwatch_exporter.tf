resource "aws_iam_role" "cluster_cloudwatch-exporter_role" {
  count = local.cluster_type == "app" ? 1 : 0
  name  = "${var.cluster_name}-cloudwatch-exporter-role"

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
          "${local.cluster_oidc_provider_id}:sub" : [
              "system:serviceaccount:ps-system:prometheus-cloudwatch-exporter-sqs"
          ],
          "${local.cluster_oidc_provider_id}:aud" : "sts.amazonaws.com"
        }
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "cluster_cloudwatch-exporter_policy" {
  count       = local.cluster_type == "app" ? 1 : 0
  name        = "${var.cluster_name}-cloudwatch-exporter-policy"
  description = "Allows Cloudwatch Exporter access to needed resources"

  policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "",
            "Effect": "Allow",
            "Action": [
                "tag:GetResources",
                "sns:List*",
                "sns:Get*",
                "logs:TestMetricFilter",
                "logs:StopQuery",
                "logs:StartQuery",
                "logs:List*",
                "logs:Get*",
                "logs:FilterLogEvents",
                "logs:Describe*",
                "ec2:DescribeTransitGateway*",
                "ec2:DescribeTags",
                "ec2:DescribeRegions",
                "ec2:DescribeInstances",
                "cloudwatch:List*",
                "cloudwatch:Get*",
                "cloudwatch:Describe*",
                "autoscaling:Describe*"
            ],
            "Resource": "*"
        }
    ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "cluster_cloudwatch-exporter_policy_attach" {
  count      = local.cluster_type == "app" ? 1 : 0
  role       = aws_iam_role.cluster_cloudwatch-exporter_role[0].name
  policy_arn = aws_iam_policy.cluster_cloudwatch-exporter_policy[0].arn
}
