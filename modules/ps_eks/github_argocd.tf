locals {
  argocd_cluster_config = merge(
    var.lattice_resource_gateway_id != "" && var.region == "us-west-2" ? {
      tlsServerName = replace(module.eks_cluster.cluster_endpoint, "https://", "")
    } : {},
    {
      name         = var.cluster_name
      endpoint     = try("https://${aws_vpclattice_service_network_resource_association.eks_api_endpoint[0].dns_entry[0].domain_name}", module.eks_cluster.cluster_endpoint)
      awsAccountId = var.account_id
      iamRoleName  = aws_iam_role.argocd.id
      caData       = module.eks_cluster.cluster_certificate_authority_data
      labels = {
        awsAccountId   = var.account_id
        awsAccountName = local.aws_account_name
        environment    = var.environment
        region         = var.region
        scope          = var.scope
        type           = local.cluster_type
      }
  })
}

resource "github_repository_file" "cluster_yaml" {
  count      = var.enable_argocd_registration ? 1 : 0
  repository = "argocd-clusters"
  branch     = "main"
  file       = "clusters/${replace(var.cluster_name, "-${var.region}", "")}-${var.region}-${var.account_id}.yaml"
  content = yamlencode({
    clusters = [local.argocd_cluster_config]
  })
  commit_message = "Managed by eks-infrastructure Terraform"
}
