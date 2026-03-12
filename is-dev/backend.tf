terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      tags = ["team:cloud_engineering", "bc:common-services", "service:eks", "cluster:is-dev-eks", "env:staging", "account:ops-tooling"]
    }
  }
}
