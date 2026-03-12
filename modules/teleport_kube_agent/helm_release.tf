resource "kubernetes_namespace" "this" {
  count = var.enabled ? 1 : 0
  metadata {
    labels = merge(local.labels, { "protected" = "true" })
    name   = "teleport"
  }
}

locals {
  helm_values = {
    proxyAddr  = "pluralsight.teleport.sh:443"
    enterprise = true
    joinParams = {
      method    = "iam"
      tokenName = var.teleport_token
    }
    kubeClusterName = var.kubernetes_cluster_name
    labels          = local.labels
    updater = {
      enabled = true
    }
    highAvailability = {
      replicaCount = 3
      podDisruptionBudget = {
        enabled      = true
        minAvailable = 1
      }
      podMonitor = {
        enabled = true
      }
    }
    log = {
      format = "json"
    }
    priorityClassName = "system-cluster-critical"
    annotations = {
      serviceAccount = {
        "eks.amazonaws.com/role-arn" = local._eks_role_arn
      }
    }
    resources    = {} #TODO: Tune Agent Pods @kclarkey
    nodeSelector = {} #TODO: Consider Taints/Tolerations for traffic segmentation @kclarkey
    tolerations  = [] #TODO: Consider Taints/Tolerations for traffic segmentation
  }
}

resource "helm_release" "teleport_agent" {
  count      = var.enabled ? 1 : 0
  name       = local.helm_release_name
  repository = "https://charts.releases.teleport.dev"
  chart      = "teleport-kube-agent"
  namespace  = local._k8s_namespace
  version    = "17.1.6"
  values = [
    yamlencode(local.helm_values)
  ]
}
