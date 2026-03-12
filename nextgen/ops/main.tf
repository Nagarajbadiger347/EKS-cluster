module "ps_eks" {
  source = "../../modules/ps_eks"

  providers = {
    aws.ops        = aws.ops
    aws.networking = aws.networking
  }

  enable_argocd_registration = false
  enable_external_secrets    = true
  enable_route53_cname       = false
  enable_velero              = false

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
  cluster_tags       = local.cluster_tags
  environment        = local.environment
  kubernetes_version = "1.33"

  public_subnet_ids  = data.aws_subnets.public.ids
  private_subnet_ids = data.aws_subnets.private.ids
  scope              = local.scope
  vpc_id             = data.aws_vpc.vpc.id

  region = var.region
}
