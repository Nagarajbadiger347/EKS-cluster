terraform {
  cloud {
    organization = "pluralsight"
    workspaces {
      name = "labs-dev-eks-us-west-2"
    }
  }
}
