variable "aws_region" {
  type = string
}

variable "aws_profile" {
  type = string
}


variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}


variable "azs" {
  type    = list(string)
  default = ["eu-central-1a", "eu-central-1b", "eu-central-1c"]
}


variable "environment" {
  type    = string
  default = "dev"
}