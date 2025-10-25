variable "aws_region" {
  type        = string
  description = "AWS region"
}

variable "aws_profile" {
  type        = string
  description = "AWS CLI profile"
}


variable "cluster_name" {
  type        = string
  description = "EKS cluster name"
  default     = "mlops-eks-dev"
}