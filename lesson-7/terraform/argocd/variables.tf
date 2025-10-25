variable "aws_region" {
  type = string
}

variable "aws_profile" {
  type = string
}

variable "k8s_cluster_name" {
  type = string
}

variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/config"
}

variable "argocd_namespace" {
  type    = string
  default = "infra-tools"
}

variable "argocd_chart_version" {
  type    = string
  default = "5.53.0"
}