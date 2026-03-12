locals {
  aws_account_name = (
    var.scope == "skills" ? split(".", local.runlevels.hosted_zone_internal_subdomain_name)[0] :
    strcontains(var.cluster_name, "ops") ? "ops-tooling" :
    "ps-${var.environment}"
  )
  short_environment        = substr(var.environment, 0, 1)
  cluster_base_url         = var.enable_route53_cname ? "${local.cluster_name_no_prefix}.${local.runlevels.hosted_zone_internal_subdomain_name}" : ""
  cluster_name_no_prefix   = try(trimprefix(var.cluster_name, regex("[e,i][d,s,p,u]-", var.cluster_name)), var.cluster_name)
  cluster_name_underscores = replace(var.cluster_name, "-", "_")
  cluster_oidc_provider_id = trimprefix(module.eks_cluster.oidc_provider_arn, regex("arn.*oidc-provider/", module.eks_cluster.oidc_provider_arn))
  cluster_type             = try(regex("^(nextgen)-", var.cluster_name)[0], regex("(app|ops|dev)-", var.cluster_name)[0])

  kms_eks_arn = coalesce(var.kms_eks_arn, lookup(local.runlevels, "kms_eks_arn", null))
  kms_ebs_arn = coalesce(var.kms_ebs_arn, lookup(local.runlevels, "kms_ebs_arn", null))

  prefix_list_ids = concat(var.prefix_list_ids,
    contains(keys(local.runlevels), "prefix_list_ip_bridge_na_ipv4_id") ?
    [local.runlevels["prefix_list_ip_bridge_na_ipv4_id"]] :
  [])

  node_groups_list = flatten([
    for subnet in [local.az_ordered_private_subnet_ids] : [
      for k, v in var.node_groups_template : {
        "${k}-${subnet.availability_zone}" = merge({ "launch_template_name" = "${var.cluster_name}-${k}-${trimprefix(subnet.availability_zone, var.region)}", "name" = "${var.cluster_name}-${k}-${trimprefix(subnet.availability_zone, var.region)}", "subnet_ids" = [subnet.id] }, v)
      }
    ]
  ])

  node_groups = { for item in local.node_groups_list :
    keys(item)[0] => values(item)[0]
  }

  raw_ssm_params = zipmap(
    data.aws_ssm_parameters_by_path.standard.names,
    nonsensitive(data.aws_ssm_parameters_by_path.standard.values)
  )
  strings_runlevels = tomap({
    for k, v in local.raw_ssm_params :
    split("/", k)[2] => v
    if length(regexall(",", v)) == 0
  })
  lists_runlevels = tomap({
    for k, v in local.raw_ssm_params :
    split("/", k)[2] => split(",", v)
    if length(regexall(",", v)) > 0
  })
  runlevels       = merge(local.strings_runlevels, local.lists_runlevels)
  enable_teleport = coalesce(var.enable_teleport, var.region == "us-west-2" ? true : false)
  vpc_id          = coalesce(var.vpc_id, lookup(local.runlevels, "vpc_id", null))
  public_subnet_ids = coalescelist(var.public_subnet_ids, [
    lookup(local.runlevels, "subnet_external_a_id", null),
    lookup(local.runlevels, "subnet_external_b_id", null),
    lookup(local.runlevels, "subnet_external_c_id", null)
  ])
  private_subnet_ids = coalescelist(var.private_subnet_ids, [
    lookup(local.runlevels, "subnet_internal_a_id", null),
    lookup(local.runlevels, "subnet_internal_b_id", null),
    lookup(local.runlevels, "subnet_internal_c_id", null)
  ])
  az_ordered_private_subnet_ids = values(zipmap(data.aws_subnet.private.*.availability_zone, data.aws_subnet.private.*.id))
  route53_zone_id               = lookup(local.runlevels, "hosted_zone_internal_subdomain_id", var.route53_zone_id)
}

variable "account_id" {}
variable "cluster_name" {}
variable "custom_oidc_thumbprints" { default = [] }
variable "cwp_falcon_auto_install" { default = "false" }
variable "enable_argocd_registration" { default = true }
variable "enable_bootstrap" { default = true }
variable "enable_efs" { default = false }
variable "enable_external_secrets" { default = false }
variable "enable_route53_cname" { default = true }
variable "enable_teleport" { default = null }
variable "enable_velero" { default = true }
variable "enable_vpc_lattice" { default = true }
variable "enabled_service_accounts" {
  type = object({
    devportal_view   = optional(bool, false)
    namespace_deploy = optional(bool, false)
  })
  nullable = false
  default  = {}
}
variable "cluster_tags" {
  description = "A map of additional tags to add to the cluster"
  type        = map(string)
  nullable    = false
  default     = {}
}
variable "environment" {}
variable "gitlab_agent_token" { default = "" }
variable "mulesoft_flex_gateway_registration" { default = "" }
variable "kms_ebs_arn" { default = "" }
variable "kms_eks_arn" { default = "" }
variable "kubernetes_version" {}
variable "node_groups_template" { default = {} }
variable "public_subnet_ids" { default = [] }
variable "private_subnet_ids" { default = [] }
variable "prefix_list_ids" { default = [] }
variable "region" {}
variable "route53_zone_id" { default = "" }
variable "lattice_resource_gateway_id" { default = "" }
variable "vpc_id" { default = "" }
variable "worker_additional_security_group_ids" { default = [] }

variable "cluster_addons" {
  type = object({
    kube_proxy = optional(object({
      enabled       = optional(bool, true)
      addon_version = optional(string)
      podlabels = optional(map(string), {
        "privileged/exempt" = "true"
      })
      resources = optional(object({
        requests = optional(object({
          cpu    = optional(string, "80m")
          memory = optional(string, "70Mi")
        }), {})
      }), {})
    }), {})

    pod_identity_agent = optional(object({
      enabled       = optional(bool, false)
      addon_version = optional(string)
      podlabels = optional(map(string), {
        "privileged/exempt" = "true"
      })
      resources = optional(object({
        requests = optional(object({
          cpu    = optional(string, "80m")
          memory = optional(string, "70Mi")
        }), {})
      }), {})
    }), {})
  })
  default  = {}
  nullable = false
}

variable "external_app_target_group" {
  type = object({
    enabled           = optional(bool, false)
    deploy_dummy_rule = optional(bool, false)
  })
  nullable = false
  default  = {}
}

variable "external_subdomain_target_group" {
  type = object({
    enabled           = optional(bool, false)
    deploy_dummy_rule = optional(bool, false)
  })
  nullable = false
  default  = {}
}

variable "external_www_target_group" {
  type = object({
    enabled           = optional(bool, false)
    deploy_dummy_rule = optional(bool, false)
  })
  nullable = false
  default  = {}
}

variable "internal_app_target_group" {
  type = object({
    enabled           = optional(bool, false)
    deploy_dummy_rule = optional(bool, false)
  })
  nullable = false
  default  = {}
}

data "aws_subnet" "private" {
  count = length(local.private_subnet_ids)
  id    = local.private_subnet_ids[count.index]
}

data "aws_ssm_parameters_by_path" "standard" {
  path = "/standard"
}



variable "scope" {
  description = "The scope of the resources"
  type        = string
  default     = "skills"
}

variable "ops_tooling_account_id" {
  description = "The AWS Account ID for the ops-tooling account"
  type        = string
  default     = "250020261267"
}

data "aws_ec2_managed_prefix_list" "vpc_lattice" {
  name = "com.amazonaws.${var.region}.vpc-lattice"
}

data "aws_ec2_managed_prefix_list" "vpc_lattice_ipv6" {
  name = "com.amazonaws.${var.region}.ipv6.vpc-lattice"
}
