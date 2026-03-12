data "aws_kms_key" "efs" {
  key_id = "alias/aws/elasticfilesystem"
}

resource "aws_efs_file_system" "this" {
  count = var.enable_efs ? 1 : 0

  creation_token = "${var.cluster_name}-efs"
  encrypted      = true
  kms_key_id     = data.aws_kms_key.efs.arn
  tags = {
    Name = "${var.cluster_name}-efs"
  }
}

resource "aws_security_group" "efs" {
  count = var.enable_efs ? 1 : 0

  name        = "${var.cluster_name}-efs"
  description = "Security Group for ${var.cluster_name} EFS file system"
  vpc_id      = local.vpc_id
}

resource "aws_security_group_rule" "eks_node_to_efs" {
  count = var.enable_efs ? 1 : 0

  security_group_id        = aws_security_group.efs[0].id
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  source_security_group_id = module.eks_cluster.node_security_group_id
}

resource "aws_security_group_rule" "efs_self" {
  count = var.enable_efs ? 1 : 0

  security_group_id        = aws_security_group.efs[0].id
  type                     = "ingress"
  from_port                = 2049
  to_port                  = 2049
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.efs[0].id
}

resource "aws_security_group_rule" "efs_outbound" {
  count = var.enable_efs ? 1 : 0

  security_group_id = aws_security_group.efs[0].id
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_efs_mount_target" "this" {
  for_each = var.enable_efs ? toset(local.private_subnet_ids) : []

  file_system_id  = aws_efs_file_system.this[0].id
  security_groups = [aws_security_group.efs[0].id]
  subnet_id       = each.value
}
