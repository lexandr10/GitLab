output "note" {
  value = "Use aws eks update-kubeconfig --region ${var.aws_region} --name ${var.cluster_name}"
}