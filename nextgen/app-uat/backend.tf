terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      name = "app-uat-eks-us-west-2"
    }
  }
}
