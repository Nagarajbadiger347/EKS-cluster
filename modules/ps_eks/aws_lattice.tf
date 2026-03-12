resource "aws_vpclattice_resource_configuration" "eks_api_endpoint" {
  provider = aws.networking
  count    = var.lattice_resource_gateway_id != "" && var.region == "us-west-2" ? 1 : 0

  name        = "${var.cluster_name}-api"
  port_ranges = ["443"]
  protocol    = "TCP"
  resource_configuration_definition {
    dns_resource {
      domain_name     = lower(replace(module.eks_cluster.cluster_endpoint, "https://", ""))
      ip_address_type = "IPV4"
    }
  }
  resource_gateway_identifier = var.lattice_resource_gateway_id
}

resource "aws_vpclattice_service_network_resource_association" "eks_api_endpoint" {
  provider = aws.networking
  count    = var.lattice_resource_gateway_id != "" && var.region == "us-west-2" ? 1 : 0

  resource_configuration_identifier = aws_vpclattice_resource_configuration.eks_api_endpoint[0].id
  service_network_identifier        = local.runlevels.lattice_service_network_ops
}
