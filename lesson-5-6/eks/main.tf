# Підтягнемо вихідні дані VPC із Remote State
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket  = "my-tf-state-mlops"     # ← ЗАМІНИТЬ
    key     = "vpc/terraform.tfstate" # той самий key, що у vpc/backend.tf
    region  = "eu-central-1"          # ← ЗАМІНИТЬ
    profile = var.aws_profile
  }
}

module "eks" {


  enable_irsa = true


  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = false


  # Managed Node Groups (CPU + GPU)
  eks_managed_node_groups = {
    cpu = {
      name           = "cpu-nodes"
      instance_types = ["t3.medium"]
      desired_size   = 2
      min_size       = 2
      max_size       = 4
      capacity_type  = "SPOT" # або "ON_DEMAND"
      labels = {
        role = "cpu"
      }
    }


    gpu = {
      name           = "gpu-nodes"
      instance_types = ["g4dn.xlarge"]
      ami_type       = "AL2_x86_64_GPU"
      desired_size   = 1
      min_size       = 1
      max_size       = 2
      labels = {
        role = "gpu"
      }
      taints = [{
        key    = "nvidia.com/gpu"
        value  = "present"
        effect = "NO_SCHEDULE"
      }]
    }
  }

  # Додаткові аддони за бажанням
  cluster_addons = {
    coredns                = { most_recent = true }
    kube-proxy             = { most_recent = true }
    vpc-cni                = { most_recent = true }
    eks-pod-identity-agent = { most_recent = true }
  }
}