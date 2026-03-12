module "ps_eks" {
  source = "../modules/ps_eks"

  providers = {
    aws.ops        = aws.ops
    aws.networking = aws.networking
  }

  account_id   = var.account_id
  cluster_name = local.cluster_name
  cluster_addons = {
    kube_proxy = {
      addon_version = "v1.33.3-eksbuild.6"
    }
    pod_identity_agent = {
      addon_version = "v1.3.9-eksbuild.3"
    }
  }
  cluster_tags            = local.cluster_tags
  custom_oidc_thumbprints = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280"]

  enable_efs = true
  enabled_service_accounts = {
    devportal_view   = true
    namespace_deploy = true
  }

  environment                 = local.environment
  gitlab_agent_token          = var.gitlab_agent_token
  kubernetes_version          = "1.33"
  lattice_resource_gateway_id = try(local.runlevels.lattice_resource_gateway_production, null)

  external_app_target_group = {
    enabled           = true
    deploy_dummy_rule = var.enable_dummy_alb_rules.external_app_target_group
  }
  external_subdomain_target_group = {
    enabled           = true
    deploy_dummy_rule = var.enable_dummy_alb_rules.external_subdomain_target_group
  }
  external_www_target_group = {
    enabled           = true
    deploy_dummy_rule = var.enable_dummy_alb_rules.external_www_target_group
  }
  internal_app_target_group = {
    enabled           = true
    deploy_dummy_rule = var.enable_dummy_alb_rules.internal_app_target_group
  }

  region = var.region


}
