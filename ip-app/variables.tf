#################
### Variables
#################

variable "region" {
  description = "The region where assets will be deployed."
  type        = string
}

variable "account_id" {
  description = "The account ID where assets will be deployed."
  type        = string
}

variable "github_app_private_key" {
  description = "GitHub private key for the GitHub App used for authentication"
  type        = string
}

variable "github_app_config" {
  description = "The GitHub organization to manage resources in."
  type        = map(string)
}

variable "gitlab_agent_token" { default = "" }

variable "tfc_aws_dynamic_credentials" {
  description = "Object containing AWS dynamic credentials configuration"
  type = object({
    default = object({
      shared_config_file = string
    })
    aliases = map(object({
      shared_config_file = string
    }))
  })
}

variable "enable_dummy_alb_rules" {
  description = "Target groups where dummy ALB rules will be deployed."
  type = object({
    external_app_target_group       = optional(bool, false),
    external_subdomain_target_group = optional(bool, false),
    external_www_target_group       = optional(bool, false)
    internal_app_target_group       = optional(bool, false)
  })
  nullable = false
  default  = {}
}

variable "enable_teleport" {
  description = "Whether the Teleport Agent and supporting infrastructure is deployed"
  type        = bool
  default     = true
}

locals {
  cluster_name = "ip-app-eks"
  environment  = "production"
  cluster_tags = {
    network_scope = "ps-current" # Legacy network Scope for Teleport Discovery/Routing
  }
  runlevels = {
    for i, name in data.aws_ssm_parameters_by_path.standard.names :
    trim(replace(name, "standard", ""), "/") => nonsensitive(data.aws_ssm_parameters_by_path.standard.values[i])
  }
}

data "aws_ssm_parameters_by_path" "standard" {
  path = "/standard"
}
