terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      tags = ["team:cloud_engineering", "bc:common-services", "service:eks", "cluster:ops-production-eks-us-west-2", "env:production", "account:ops-tooling"]
    }
  }
}
