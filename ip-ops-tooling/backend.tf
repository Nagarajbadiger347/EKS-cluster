terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      tags = ["team:cloud_engineering", "bc:common-services", "service:eks", "cluster:ip-ops-eks", "env:production", "account:ops-tooling"]
    }
  }
}
