data "aws_vpc" "vpc" {
  filter {
    name   = "tag:Name"
    values = ["ps-stage"]
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.vpc.id]
  }
  filter {
    name   = "tag:Name"
    values = ["ps-stage-default-private-*"]
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.vpc.id]
  }
  filter {
    name   = "tag:Name"
    values = ["ps-stage-default-public-*"]
  }
}

data "aws_kms_key" "ebs" {
  key_id = "alias/aws/ebs"
}

data "aws_kms_key" "eks" {
  key_id = "alias/aws/eks"
}

# data "aws_prefix_list" "ip_bridge_na_ipv4" {
#   name = "ip-bridge-na-ipv4"
# }
