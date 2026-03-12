/* -------------------------------------------------------------------------- */
/*                              AWS AUTH MAPPING                              */
/* -------------------------------------------------------------------------- */
data "aws_iam_roles" "sso" {
  for_each    = local.access_entries_sso
  path_prefix = "/aws-reserved/sso.amazonaws.com/"
  name_regex  = "AWSReservedSSO_${each.key}_[^_]+"
}

locals {
  access_entries_static = merge(
    local.enable_teleport ? {
      ops-teleport-agent = {
        kubernetes_groups = ["teleport"]
        principal_arn     = "arn:aws:iam::${var.account_id}:role/ops-teleport-agent"
      }
    } : {},
    {
      argocd = {
        principal_arn = aws_iam_role.argocd.arn
        policy_associations = {
          cluster_admin = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
            access_scope = {
              type = "cluster"
            }
          }
        }
      }
    },
    {
      org-admins = {
        kubernetes_groups = ["okta:exp_cloud_engineering"]
        principal_arn     = "arn:aws:iam::${var.account_id}:role/org-admins/CloudAdmin"
        policy_associations = {
          cluster_admin = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
            access_scope = {
              type = "cluster"
            }
          }
        }
      }
      platform-deploy = {
        kubernetes_groups = ["platform-deploy"]
        principal_arn     = aws_iam_role.platform_deploy.arn
      }
  })
  access_entries_sso = {
    CloudAdmin = {
      policy_associations = {
        cluster_admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
    DevOps = {
      policy_associations = {
        cluster_admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
    ReadOnly = {
      policy_associations = {
        view = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
    SecurityPowerUser = {
      policy_associations = {
        view = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  access_entries = merge(
    { for key, config in local.access_entries_sso : key => {
      principal_arn       = one(data.aws_iam_roles.sso[key].arns)
      policy_associations = config.policy_associations
      }
      if length(data.aws_iam_roles.sso[key].arns) > 0
    },
    local.access_entries_static
  )
}

/* -------------------------------------------------------------------------- */
/*                                CLUSTER ADDON                               */
/* -------------------------------------------------------------------------- */

locals {
  cluster_addons = merge(
    (
      var.cluster_addons.kube_proxy.enabled ? {
        kube-proxy = {
          addon_version = var.cluster_addons.kube_proxy.addon_version
          configuration_values = jsonencode({
            resources = var.cluster_addons.kube_proxy.resources,
            podLabels = var.cluster_addons.pod_identity_agent.podlabels
          })
        }
      } : {}
    ),
    (
      var.cluster_addons.pod_identity_agent.enabled ? {
        eks-pod-identity-agent = {
          addon_version = var.cluster_addons.pod_identity_agent.addon_version
          configuration_values = jsonencode({
            resources = var.cluster_addons.pod_identity_agent.resources
          })
        }
      } : {}
    )
  )
}


/* -------------------------------------------------------------------------- */
/*                                 EKS CLUSTER                                */
/* -------------------------------------------------------------------------- */
module "eks_cluster" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  addons = local.cluster_addons

  access_entries                           = local.access_entries
  authentication_mode                      = "API"
  enable_cluster_creator_admin_permissions = true

  enabled_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
  create_kms_key    = false
  encryption_config = {
    provider_key_arn = local.kms_eks_arn
    resources        = ["secrets"]
  }
  endpoint_public_access       = false
  endpoint_public_access_cidrs = []
  security_group_name          = var.cluster_name
  security_group_description   = "EKS cluster security group."
  security_group_additional_rules = {
    external_ingress = {
      description     = "Allow ingress from permitted cidrs"
      protocol        = "tcp"
      from_port       = 443
      to_port         = 443
      type            = "ingress"
      cidr_blocks     = ["10.0.0.0/8"]
      prefix_list_ids = local.prefix_list_ids
    }
    ingress_node_sg = {
      description                = "Allow all traffic from node security group"
      protocol                   = "-1"
      from_port                  = 0
      to_port                    = 0
      type                       = "ingress"
      source_node_security_group = true
    }
  }
  service_ipv4_cidr       = "10.255.0.0/16"
  cluster_tags            = var.cluster_tags
  custom_oidc_thumbprints = var.custom_oidc_thumbprints
  eks_managed_node_groups = local.node_groups

  fargate_profiles = {
    karpenter = {
      iam_role_name            = "${var.cluster_name}-fargate-karpenter"
      iam_role_use_name_prefix = false
      selectors = [
        { namespace = "ps-system",
          labels = {
            "app.kubernetes.io/name" = "karpenter"
          }
        }
      ]
      subnet_ids = local.private_subnet_ids
    }
  }

  iam_role_name = var.cluster_name
  enable_irsa   = true

  node_security_group_additional_rules = merge(
    {
      egress_all = {
        description      = "Allow all egress"
        protocol         = "-1"
        from_port        = 0
        to_port          = 0
        type             = "egress"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
      }
      # overriding node_security_group_recommended_rules ingress_nodes_ephemeral built in rule
      ingress_nodes_ephemeral = {
        description = "Node to node all ports/protocols"
        protocol    = "-1"
        from_port   = 0
        to_port     = 0
        type        = "ingress"
        self        = true
      }
      ingress_cluster_sg = {
        description                   = "Allow all traffic from cluster security group"
        protocol                      = "-1"
        from_port                     = 0
        to_port                       = 0
        type                          = "ingress"
        source_cluster_security_group = true
      }
    },
    var.enable_vpc_lattice ? {
      vpc_lattice_ingress = {
        description     = "Allow ingress from VPC Lattice"
        protocol        = "-1"
        from_port       = 0
        to_port         = 0
        type            = "ingress"
        prefix_list_ids = [data.aws_ec2_managed_prefix_list.vpc_lattice.id, data.aws_ec2_managed_prefix_list.vpc_lattice_ipv6.id]
      }
    } : {}
  )

  node_security_group_description = "Security group for all nodes in the cluster."
  node_security_group_name        = var.cluster_name
  node_security_group_tags        = { "karpenter.sh/discovery" = var.cluster_name }

  prefix_separator = ""
  subnet_ids       = local.private_subnet_ids
  vpc_id           = local.vpc_id
}

resource "aws_ec2_tag" "subnets" {
  for_each    = toset(concat(local.private_subnet_ids, local.public_subnet_ids))
  resource_id = each.key
  key         = "kubernetes.io/cluster/${var.cluster_name}"
  value       = "shared"
}

resource "aws_security_group_rule" "primary_cluster_sg_allow_all_ingress_cluster_sg" {
  security_group_id        = module.eks_cluster.cluster_primary_security_group_id
  description              = "Allow all traffic from cluster security group"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = module.eks_cluster.cluster_security_group_id
}

resource "aws_security_group_rule" "primary_cluster_sg_allow_all_ingress_node_sg" {
  security_group_id        = module.eks_cluster.cluster_primary_security_group_id
  description              = "Allow all traffic from node security group"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = module.eks_cluster.node_security_group_id
}

resource "aws_security_group_rule" "node_sg_allow_all_ingress_primary_cluster_sg" {
  security_group_id        = module.eks_cluster.node_security_group_id
  description              = "Allow all traffic from primary cluster security group"
  type                     = "ingress"
  from_port                = 0
  to_port                  = 0
  protocol                 = "-1"
  source_security_group_id = module.eks_cluster.cluster_primary_security_group_id
}

data "aws_eks_cluster_auth" "eks_cluster" {
  name = module.eks_cluster.cluster_name
}

provider "kubernetes" {
  host                   = module.eks_cluster.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks_cluster.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.eks_cluster.token
}
