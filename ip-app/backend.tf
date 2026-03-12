terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      tags = ["team:cloud_engineering", "bc:common-services", "service:eks", "cluster:ip-app-eks", "env:production"]
    }
  }
}
