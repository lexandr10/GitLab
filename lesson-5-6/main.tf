module "vpc" {
  source      = "./vpc"
  aws_region  = var.aws_region
  aws_profile = var.aws_profile
}


module "eks" {
  source       = "./eks"
  aws_region   = var.aws_region
  aws_profile  = var.aws_profile
  cluster_name = var.cluster_name
}