locals {
  global_tags = {
    bc                 = "common-services"
    service            = "eks"
    env                = local.environment
    kubernetes_cluster = local.cluster_name
    slack_channel      = "ops"
    source             = "https://github.com/ps-ops/eks-infrastructure"
    team               = "exp_cloud_engineering"
  }
}

# 1. Provider for the main account where the EKS cluster lives.
provider "aws" {
  shared_config_files = [var.tfc_aws_dynamic_credentials.default.shared_config_file]
  region              = var.region
  default_tags {
    tags = local.global_tags
  }
}

# 2. Provider for the ops-tooling account for Secrets Manager.
provider "aws" {
  alias               = "ops"
  shared_config_files = [var.tfc_aws_dynamic_credentials.aliases["ops"].shared_config_file]
  region              = var.region
  default_tags {
    tags = local.global_tags
  }
}

# 3. Provider for VPC Lattice resources.
provider "aws" {
  alias               = "networking"
  shared_config_files = [var.tfc_aws_dynamic_credentials.aliases["networking"].shared_config_file]
  region              = var.region
  default_tags {
    tags = local.global_tags
  }
}

provider "github" {
  owner = var.github_app_config["owner"]
  app_auth {
    id              = var.github_app_config["app_id"]
    installation_id = var.github_app_config["app_installation_id"]
    pem_file        = var.github_app_private_key
  }
}

terraform {
  required_providers {
    local = {
      source = "hashicorp/local"
    }
  }
}
