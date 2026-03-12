terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      tags = ["team:cloud_engineering", "bc:common-services", "service:eks", "cluster:app-stage-eks-us-west-2", "env:stage", "account:ps-app-stage"]
    }
  }
}
