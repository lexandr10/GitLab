# Lesson 7: ArgoCD Deployment on EKS

Цей проєкт розгортає ArgoCD на AWS EKS кластері використовуючи Terraform та Helm.

## 📋 Зміст

- [Передумови](#передумови)
- [Налаштування](#налаштування)
- [Запуск](#запуск)
- [Доступ до ArgoCD](#доступ-до-argocd)
- [GitOps](#gitops)

## 🔧 Передумови

### Інструменти

1. **Terraform** (>= 1.5.0)
2. **AWS CLI** з налаштованими credentials
3. **kubectl** для роботи з Kubernetes
4. **helm** для роботи з Helm charts
5. **Доступ до EKS кластера** (наприклад, з lesson-5-6)

### Перевірка передумов

```bash
# Перевір версії
terraform version
kubectl version --client
helm version

# Перевір AWS доступ
aws sts get-caller-identity --profile <your_profile>

# Перевір доступ до EKS кластера
kubectl get nodes
```

## 🛠️ Налаштування

### 1. Налаштуй kubeconfig

```bash
# Підключися до EKS кластера
aws eks update-kubeconfig \
  --name <your-cluster-name> \
  --region <your-region> \
  --profile <your_profile>

# Перевір підключення
kubectl get nodes
```

### 2. Конфігурація змінних

Створи файл `terraform.tfvars` з твоїми значеннями:

```bash
cd terraform/argocd
cp terraform.tfvars.example terraform.tfvars
```

Редагуй `terraform.tfvars`:

```hcl
aws_region        = "eu-central-1"    # Твій AWS region
aws_profile       = "default"         # Твій AWS profile
k8s_cluster_name  = "mlops-eks-dev"   # Назва EKS кластера
kubeconfig_path   = "~/.kube/config"  # Шлях до kubeconfig
argocd_namespace  = "infra-tools"     # Namespace для ArgoCD
argocd_chart_version = "5.53.0"       # Версія ArgoCD
```

### 3. Опційно: Налаштуй backend (S3 для state)

Якщо хочеш зберігати state в S3 (рекомендовано для production):

```bash
# Створи файл backend.tf (приклад backend.s3.example)
terraform {
  backend "s3" {
    bucket         = "my-tf-state-mlops"
    key            = "argocd/terraform.tfstate"
    region         = "eu-central-1"
    dynamodb_table = "tf-locks-mlops"
    encrypt        = true
    profile        = "<your_profile>"
  }
}
```

## 🚀 Запуск

### Ініціалізація

```bash
cd terraform/argocd
terraform init
```

### План розгортання

```bash
terraform plan
```

### Розгортання

```bash
# Автоматичне підтвердження
terraform apply -auto-approve

# АБО з ручним підтвердженням
terraform apply
```

### Перевірка

```bash
# Перевір поди ArgoCD
kubectl get pods -n infra-tools

# Перевір сервіси
kubectl get svc -n infra-tools

# Перевір deployment
kubectl get deployment -n infra-tools
```

## 🌐 Доступ до ArgoCD

### Port-forward UI

```bash
# Запусти port-forward для UI
kubectl port-forward svc/argocd-server -n infra-tools 8080:80
```

Відкрий браузер: http://localhost:8080

### Отримання паролю адміністратора

```bash
# Windows PowerShell
kubectl -n infra-tools get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | ForEach-Object { [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($_)) }

# Linux/macOS
kubectl -n infra-tools get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
```

**Логін:** `admin`

### ArgoCD CLI

```bash
# Встанови ArgoCD CLI
# Windows
scoop install argocd

# macOS
brew install argocd

# Linux
curl -sSL -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x /usr/local/bin/argocd

# Логін
argocd login localhost:8080
```


## 🧹 Видалення

```bash
cd terraform/argocd
terraform destroy
```
