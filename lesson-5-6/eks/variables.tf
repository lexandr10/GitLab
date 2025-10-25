variable "aws_region" {
  type = string
}

variable "aws_profile" {
  type = string
}

variable "cluster_name" {
  type = string
}


variable "environment" {
  type    = string
  default = "dev"
}