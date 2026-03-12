resource "kubernetes_priority_class_v1" "overprovisioning" {
  metadata {
    name = "overprovisioning"
  }
  description    = "This priority class should be used for node overprovisioning."
  global_default = false
  value          = -10
}

resource "kubernetes_priority_class_v1" "schedule_priority" {
  metadata {
    name = "schedule-priority"
  }
  description = "This priority class should be used for workloads which have specific node scheduling requirements."
  value       = 10000
}
