locals {
  ssm_key = length(regexall("^[e,i][d,s,p,u]-", var.cluster_name)) > 0 ? "eks_${local.cluster_type}" : local.cluster_name_underscores
}

resource "aws_ssm_parameter" "cluster_endpoint" {
  name  = "/standard/${local.ssm_key}_cluster_endpoint"
  type  = "String"
  value = module.eks_cluster.cluster_endpoint
}

resource "aws_ssm_parameter" "cluster_name" {
  name  = "/standard/${local.ssm_key}_cluster_name"
  type  = "String"
  value = module.eks_cluster.cluster_name
}

resource "aws_ssm_parameter" "cluster_oidc_provider_arn" {
  name  = "/standard/${local.ssm_key}_cluster_oidc_provider_arn"
  type  = "String"
  value = module.eks_cluster.oidc_provider_arn
}

resource "aws_ssm_parameter" "cluster_oidc_provider_id" {
  name  = "/standard/${local.ssm_key}_cluster_oidc_provider_id"
  type  = "String"
  value = local.cluster_oidc_provider_id
}

resource "aws_ssm_parameter" "cluster_primary_security_group_id" {
  name  = "/standard/${local.ssm_key}_cluster_primary_security_group_id"
  type  = "String"
  value = module.eks_cluster.cluster_primary_security_group_id
}

resource "aws_ssm_parameter" "worker_iam_role_arn" {
  name  = "/standard/${local.ssm_key}_worker_iam_role_arn"
  type  = "String"
  value = aws_iam_role.node_role.arn
}

resource "aws_ssm_parameter" "worker_security_group_id" {
  name  = "/standard/${local.ssm_key}_worker_security_group_id"
  type  = "String"
  value = module.eks_cluster.node_security_group_id
}

#TODO: Consider Deprecation of Legacy Parameter @kclarkey
resource "aws_ssm_parameter" "external_target_group" {
  count = var.external_app_target_group.enabled ? 1 : 0
  name  = "/standard/${local.ssm_key}_external_target_group_arn"
  type  = "String"
  value = element(concat(aws_lb_target_group.external_app_target_group.*.arn, [""]), 0)
}

resource "aws_ssm_parameter" "external_app_target_group" {
  count = var.external_app_target_group.enabled ? 1 : 0
  name  = "/standard/${local.ssm_key}_external_app_target_group_arn"
  type  = "String"
  value = element(concat(aws_lb_target_group.external_app_target_group.*.arn, [""]), 0)
}

resource "aws_ssm_parameter" "external_subdomain_target_group" {
  count = var.external_subdomain_target_group.enabled ? 1 : 0
  name  = "/standard/${local.ssm_key}_external_subdomain_target_group_arn"
  type  = "String"
  value = element(concat(aws_lb_target_group.external_subdomain_target_group.*.arn, [""]), 0)
}

resource "aws_ssm_parameter" "external_www_target_group" {
  count = var.external_www_target_group.enabled ? 1 : 0
  name  = "/standard/${local.ssm_key}_external_www_target_group_arn"
  type  = "String"
  value = element(concat(aws_lb_target_group.external_www_target_group.*.arn, [""]), 0)
}

#TODO: Consider Deprecation of Legacy Parameter @kclarkey
resource "aws_ssm_parameter" "internal_target_group" {
  count = var.internal_app_target_group.enabled ? 1 : 0
  name  = "/standard/${local.ssm_key}_internal_target_group_arn"
  type  = "String"
  value = element(concat(aws_lb_target_group.internal_app_target_group.*.arn, [""]), 0)
}

resource "aws_ssm_parameter" "internal_app_target_group" {
  count = var.internal_app_target_group.enabled ? 1 : 0
  name  = "/standard/${local.ssm_key}_internal_app_target_group_arn"
  type  = "String"
  value = element(concat(aws_lb_target_group.internal_app_target_group.*.arn, [""]), 0)
}

resource "aws_ssm_parameter" "efs_file_system" {
  count = var.enable_efs ? 1 : 0
  name  = "/standard/${local.ssm_key}_efs_file_system_id"
  type  = "String"
  value = aws_efs_file_system.this[0].id
}

resource "aws_ssm_parameter" "efs_file_security_group" {
  count = var.enable_efs ? 1 : 0
  name  = "/standard/${local.ssm_key}_efs_security_group_id"
  type  = "String"
  value = aws_security_group.efs[0].id
}
