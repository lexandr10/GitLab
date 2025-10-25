# AWS лише для зручності (наприклад, якщо потрібні data‑джерела). Можна й без нього.
provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}


# Kubernetes provider очікує, що kubeconfig вже налаштовано (eks update-kubeconfig).
# Перевіряючий може підставити KUBECONFIG через env або стандартний шлях.
provider "kubernetes" {
  config_path = var.kubeconfig_path
}


provider "helm" {
  kubernetes {
    config_path = var.kubeconfig_path
  }
}