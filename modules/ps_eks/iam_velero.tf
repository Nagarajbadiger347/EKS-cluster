resource "aws_iam_role" "cluster_backup" {
  count = var.enable_velero ? 1 : 0
  name  = "${var.cluster_name}-backup"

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
          "${local.cluster_oidc_provider_id}:sub" : "system:serviceaccount:ps-system:velero",
          "${local.cluster_oidc_provider_id}:aud" : "sts.amazonaws.com"
        }
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "cluster_backup" {
  count       = var.enable_velero ? 1 : 0
  name        = "${var.cluster_name}-backup"
  description = "Allows cluster access to the S3 bucket prefix to manage backups"

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ec2:DescribeVolumes",
        "ec2:DescribeSnapshots",
        "ec2:CreateTags",
        "ec2:CreateVolume",
        "ec2:CreateSnapshot",
        "ec2:DeleteSnapshot"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:DeleteObject",
        "s3:PutObject",
        "s3:AbortMultipartUpload",
        "s3:ListMultipartUploadParts"
      ],
      "Resource": [
        "arn:aws:s3:::ip-kubernetes-backups-${local.runlevels.account_backup_id}-${var.region}/${local.aws_account_name}/${var.cluster_name}*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::ip-kubernetes-backups-${local.runlevels.account_backup_id}-${var.region}"
      ]
    },
    {
      "Effect": "Allow",
      "Action": [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey"
      ],
      "Resource": "${local.runlevels.kms_orgwide_s3_backups_arn}"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "cluster_backup" {
  count      = var.enable_velero ? 1 : 0
  role       = aws_iam_role.cluster_backup[0].name
  policy_arn = aws_iam_policy.cluster_backup[0].arn
}
