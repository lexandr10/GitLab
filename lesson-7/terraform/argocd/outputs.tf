output "argocd_namespace" { value = var.argocd_namespace }
output "argocd_release_name" { value = helm_release.argocd.name }