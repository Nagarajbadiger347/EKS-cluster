resource "kubernetes_namespace" "ps_system" {
  metadata {
    annotations = {
      "helm.sh/resource-policy" = "keep"
    }

    labels = {
      "elbv2.k8s.aws/pod-readiness-gate-inject" = "enabled"
      "protected"                               = "true"
    }

    name = "ps-system"
  }
}
