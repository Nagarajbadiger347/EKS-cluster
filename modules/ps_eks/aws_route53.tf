#Deprecated - lets get rid of this and use the AWS endpoint globally

resource "aws_route53_record" "cluster_api" {
  count   = var.enable_route53_cname ? 1 : 0
  name    = "api.${local.cluster_base_url}"
  records = [trimprefix(module.eks_cluster.cluster_endpoint, "https://")]
  ttl     = "60"
  type    = "CNAME"
  zone_id = local.runlevels.hosted_zone_internal_subdomain_id
}
