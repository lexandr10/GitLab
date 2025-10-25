# Namespace для інфраструктурних інструментів
resource "kubernetes_namespace" "argocd" {
  metadata { name = var.argocd_namespace }
}


# Репозиторій чарта ArgoCD (argo-helm)
data "helm_repository" "argo" {
  name = "argo"
  url  = "https://argoproj.github.io/argo-helm"
}


# Встановлення ArgoCD як Helm‑реліза
resource "helm_release" "argocd" {
  name       = "argocd"
  repository = data.helm_repository.argo.url
  chart      = "argo-cd"
  version    = var.argocd_chart_version
  namespace  = kubernetes_namespace.argocd.metadata[0].name


  values = [file("${path.module}/values/argocd-values.yaml")]


  timeout          = 600
  wait             = true
  create_namespace = false
}