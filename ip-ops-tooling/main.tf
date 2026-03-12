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
  enabled_service_accounts = {
    devportal_view   = false
    namespace_deploy = true
  }
  environment                 = local.environment
  gitlab_agent_token          = var.gitlab_agent_token
  kubernetes_version          = "1.33"
  lattice_resource_gateway_id = try(local.runlevels.lattice_resource_gateway_bridge, null)
  region                      = var.region

}
