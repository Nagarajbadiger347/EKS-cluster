resource "aws_iam_role" "cluster_dns_role" {
  count = local.route53_zone_id == "" ? 0 : 1
  name  = "${var.cluster_name}-dns-role"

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
          "${local.cluster_oidc_provider_id}:sub" : "system:serviceaccount:ps-system:external-dns",
          "${local.cluster_oidc_provider_id}:aud" : "sts.amazonaws.com"
        }
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "cluster_dns_policy" {
  count       = local.route53_zone_id == "" ? 0 : 1
  name        = "${var.cluster_name}-dns-policy"
  description = "Allows cluster access to the hosted zone for external DNS"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "route53:ChangeResourceRecordSets"
      ],
      "Resource": "arn:aws:route53:::hostedzone/${local.route53_zone_id}"
    },
    {
      "Effect": "Allow",
      "Action": [
        "route53:ListHostedZones",
        "route53:ListResourceRecordSets"
      ],
      "Resource": [
      "*"
      ]
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "cluster_dns_policy_attach" {
  count      = local.route53_zone_id == "" ? 0 : 1
  role       = aws_iam_role.cluster_dns_role[0].name
  policy_arn = aws_iam_policy.cluster_dns_policy[0].arn
}
