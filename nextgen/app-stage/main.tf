module "ps_eks" {
  source = "../../modules/ps_eks"

  providers = {
    aws.ops        = aws.ops
    aws.networking = aws.networking
  }

  mulesoft_flex_gateway_registration = var.mulesoft_flex_gateway_registration

  enable_bootstrap     = false
  enable_route53_cname = false
  enable_teleport      = false
  enable_velero        = false

  account_id   = var.account_id
  cluster_name = local.cluster_name
  cluster_addons = {
    kube_proxy = {
      addon_version = "v1.33.3-eksbuild.6"
    }
    pod_identity_agent = {
      enabled       = true
      addon_version = "v1.3.9-eksbuild.3"
    }
  }
  cluster_tags       = local.cluster_tags
  environment        = local.environment
  kms_ebs_arn        = data.aws_kms_key.ebs.arn
  kms_eks_arn        = data.aws_kms_key.eks.arn
  kubernetes_version = "1.33"


  public_subnet_ids  = data.aws_subnets.public.ids
  private_subnet_ids = data.aws_subnets.private.ids
  scope              = local.scope
  vpc_id             = data.aws_vpc.vpc.id

  region = var.region
}
