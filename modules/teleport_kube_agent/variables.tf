variable "enabled" {
  type        = bool
  description = "Whether the Teleport Agent and supporting infrastructure is deployed"
  default     = true
}

variable "kubernetes_cluster_name" {
  type        = string
  description = "The name of the Kubernetes cluster. Which will be used when registering the cluster with Teleport."
  nullable    = false
}

variable "teleport_token" {
  type        = string
  description = "The name of the token which will be used to register the teleport-agent service with the cluster"
  nullable    = false
}

variable "eks_iam_oidc_id" {
  type        = string
  description = "The ID of the OIDC provider for the EKS cluster"
  nullable    = false
}