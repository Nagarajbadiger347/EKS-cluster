terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      name = "app-prod-eks-us-west-2"
    }
  }
}
