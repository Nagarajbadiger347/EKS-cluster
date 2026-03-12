terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      tags = ["team:cloud_engineering", "bc:common-services", "service:eks", "cluster:nextgen-dev-eks", "env:dev", "account:vnext-dev"]
    }
  }
}
