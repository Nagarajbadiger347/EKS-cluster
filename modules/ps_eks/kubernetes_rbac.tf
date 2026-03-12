resource "kubernetes_service_account" "platform_deploy" {
  metadata {
    name      = "platform-deploy"
    namespace = "kube-system"
    labels = {
      name = "platform-deploy"
    }
  }
}

resource "kubernetes_secret" "platform_deploy" {
  metadata {
    annotations = {
      "kubernetes.io/service-account.name" = kubernetes_service_account.platform_deploy.metadata[0].name
    }
    name      = "platform-deploy-token"
    namespace = "kube-system"
  }
  type = "kubernetes.io/service-account-token"
}

resource "kubernetes_cluster_role_binding" "platform_deploy" {
  metadata {
    name = "platform-deploy"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "platform-deploy"
  }
  subject {
    kind      = "ServiceAccount"
    name      = "platform-deploy"
    namespace = "kube-system"
  }
}

resource "kubernetes_service_account" "dev_portal_view" {
  count = var.enabled_service_accounts.devportal_view == true ? 1 : 0

  metadata {
    name      = "dev-portal-view"
    namespace = "default"
    labels = {
      name = "dev-portal-view"
    }
  }
  lifecycle {
    ignore_changes = [
      secret
    ]
  }
}

resource "kubernetes_secret" "dev_portal_view" {
  count = var.enabled_service_accounts.devportal_view == true ? 1 : 0

  metadata {
    annotations = {
      "kubernetes.io/service-account.name" = kubernetes_service_account.dev_portal_view[0].metadata[0].name
    }
    name      = "dev-portal-view-token"
    namespace = "default"
  }
  type = "kubernetes.io/service-account-token"
}

resource "kubernetes_cluster_role_binding" "dev_portal_view" {
  count = var.enabled_service_accounts.devportal_view == true ? 1 : 0

  metadata {
    name = "dev-portal-view"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "view"
  }
  subject {
    kind      = "ServiceAccount"
    name      = "dev-portal-view"
    namespace = "default"
  }
}

resource "kubernetes_service_account" "namespace_deploy" {
  count = var.enabled_service_accounts.namespace_deploy == true ? 1 : 0

  metadata {
    name      = "namespace-deploy"
    namespace = "kube-system"
    labels = {
      name = "namespace-deploy"
    }
  }
}

resource "kubernetes_secret" "namespace_deploy" {
  count = var.enabled_service_accounts.namespace_deploy == true ? 1 : 0

  metadata {
    annotations = {
      "kubernetes.io/service-account.name" = kubernetes_service_account.namespace_deploy[0].metadata[0].name
    }
    name      = "namespace-deploy-token"
    namespace = "kube-system"
  }
  type = "kubernetes.io/service-account-token"
}

resource "kubernetes_cluster_role" "namespace_deploy" {
  count = var.enabled_service_accounts.namespace_deploy == true ? 1 : 0

  metadata {
    name = "namespace-deploy"
  }
  rule {
    api_groups = [
      "",
      "monitoring.coreos.com",
      "networking.k8s.io",
      "rbac.authorization.k8s.io",
      "rbacmanager.reactiveops.io"
    ]
    resources = [
      "alertmanagers",
      "clusterroles",
      "ingresses",
      "namespaces",
      "rbacdefinitions",
      "rolebindings",
      "secrets",
      "serviceaccounts"
    ]
    verbs = ["*"]
  }
}

resource "kubernetes_cluster_role_binding" "namespace_deploy" {
  count = var.enabled_service_accounts.namespace_deploy == true ? 1 : 0

  metadata {
    name = "namespace-deploy"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "namespace-deploy"
  }
  subject {
    kind      = "ServiceAccount"
    name      = "namespace-deploy"
    namespace = "kube-system"
  }
}

resource "kubernetes_cluster_role_binding" "okta_view_role" {
  metadata {
    name = "okta-view-role"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "view"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "okta:Everyone"
  }
}

resource "kubernetes_cluster_role_binding" "okta_node_view_role" {
  metadata {
    name = "okta-node-view-role"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "eks:nodewatcher"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "okta:Everyone"
  }
}

resource "kubernetes_cluster_role_binding" "okta_admin_role" {
  metadata {
    name = "okta-admin-role"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "cluster-admin"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "okta:exp_cloud_engineering"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "okta:exp_devops"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "okta:exp_mlops"
  }
}

resource "kubernetes_service_account" "vault_auth" {
  metadata {
    name      = "vault-auth"
    namespace = "default"
    labels = {
      name = "vault-auth"
    }
  }
}

resource "kubernetes_secret" "vault_auth" {
  metadata {
    annotations = {
      "kubernetes.io/service-account.name" = kubernetes_service_account.vault_auth.metadata[0].name
    }
    name      = "vault-auth-token"
    namespace = "default"
  }

  type = "kubernetes.io/service-account-token"
}

resource "kubernetes_cluster_role_binding" "vault_auth" {
  metadata {
    name = "vault-auth"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "system:auth-delegator"
  }
  subject {
    kind      = "ServiceAccount"
    name      = "vault-auth"
    namespace = "default"
  }
}

resource "kubernetes_cluster_role" "crd_view" {
  metadata {
    name = "crd-view"
    labels = {
      "rbac.authorization.k8s.io/aggregate-to-view" = "true"
    }
  }
  rule {
    api_groups = [
      "apiextensions.k8s.io"
    ]
    resources = [
      "customresourcedefinitions"
    ]
    verbs = ["get", "list", "watch"]
  }
}

resource "kubernetes_cluster_role_binding" "crd_view" {
  metadata {
    name = "crd-view"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "crd-view"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "system:serviceaccounts"
  }
}

/* -------------------------------------------------------------------------- */
/*                            TARGET GROUP BINDING                            */
/* -------------------------------------------------------------------------- */

resource "kubernetes_cluster_role" "elbv2_tgb_view" {
  metadata {
    name = "elbv2-tgb-view"
    labels = {
      "rbac.authorization.k8s.io/aggregate-to-view" = "true"
    }
  }
  rule {
    api_groups = [
      "elbv2.k8s.aws"
    ]
    resources = [
      "targetgroupbindings"
    ]
    verbs = ["get", "list", "watch"]
  }
}

resource "kubernetes_cluster_role" "elbv2_tgb_edit" {
  metadata {
    name = "elbv2-tgb-edit"
    labels = {
      "rbac.authorization.k8s.io/aggregate-to-edit"  = "true"
      "rbac.authorization.k8s.io/aggregate-to-admin" = "true"
    }
  }
  rule {
    api_groups = [
      "elbv2.k8s.aws"
    ]
    resources = [
      "targetgroupbindings"
    ]
    verbs = ["get", "list", "watch", "create", "update", "patch", "delete"]
  }
}

/* -------------------------------------------------------------------------- */
/*                            TELEPORT CLUSTER ROLE & BINDING                 */
/* -------------------------------------------------------------------------- */


resource "kubernetes_cluster_role" "teleport_cluster_role" {
  count = local.enable_teleport ? 1 : 0
  metadata {
    name = "teleport"
  }
  rule {
    api_groups = [
      ""
    ]
    resources = [
      "users",
      "groups",
      "serviceaccounts"
    ]
    verbs = ["impersonate"]
  }
  rule {
    api_groups = [
      ""
    ]
    resources = [
      "pods"
    ]
    verbs = ["get"]
  }
  rule {
    api_groups = [
      "authorization.k8s.io"
    ]
    resources = [
      "selfsubjectaccessreviews",
      "selfsubjectrulesreviews"
    ]
    verbs = ["create"]
  }
}

resource "kubernetes_cluster_role_binding" "teleport_cluster_role_binding" {
  count = local.enable_teleport ? 1 : 0
  metadata {
    name = "teleport"
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "teleport"
  }
  subject {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Group"
    name      = "teleport"
  }
}