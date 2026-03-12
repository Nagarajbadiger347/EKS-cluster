#################
### Variables
#################

variable "region" {
  description = "The region where assets will be deployed."
  type        = string
  default     = "us-west-2"
}

variable "account_id" {
  description = "The account ID where assets will be deployed."
  type        = string
  default     = "143095308946"
}

variable "mulesoft_flex_gateway_registration" {
  default     = ""
  description = "The registration yaml for Mulesoft Flex Gateway."
  type        = string
}

variable "enable_teleport" {
  description = "Whether the Teleport Agent and supporting infrastructure is deployed"
  type        = bool
  default     = true
}

variable "github_app_private_key" {
  description = "GitHub private key for the GitHub App used for authentication"
  type        = string
}

variable "github_app_config" {
  description = "The GitHub organization to manage resources in."
  type        = map(string)
}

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

locals {
  cluster_name = "labs-${local.environment}-eks-${var.region}"
  environment  = "dev"
  cluster_tags = {
    network_scope = "ps-next" # VNext network Scope for Teleport Discovery/Routing
  }
  scope = "ps-app"
}
