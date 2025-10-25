# Lesson 5-6: AWS EKS Infrastructure with Terraform

Цей проєкт автоматизує розгортання AWS EKS кластера з VPC використовуючи Terraform.

## 📋 Зміст

- [Передумови](#передумови)
- [Налаштування](#налаштування)
- [Конфігурація](#конфігурація)
- [Запуск](#запуск)
- [Структура проєкту](#структура-проєкту)

## 🔧 Передумови

### Встановлення інструментів

1. **Terraform** (>= 1.5.0)

   ```bash
   # Windows
   winget install HashiCorp.Terraform

   # macOS
   brew install terraform

   # Linux
   wget https://releases.hashicorp.com/terraform/1.9.5/terraform_1.9.5_linux_amd64.zip
   unzip terraform_1.9.5_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```

2. **AWS CLI**

   ```bash
   # Windows
   winget install Amazon.AWSCLI

   # macOS
   brew install awscli

   # Linux
   curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
   unzip awscliv2.zip
   sudo ./aws/install
   ```

3. **kubectl** (для роботи з EKS)

   ```bash
   # Windows
   winget install Kubernetes.kubectl

   # macOS
   brew install kubectl

   # Linux
   curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
   chmod +x kubectl
   sudo mv kubectl /usr/local/bin/
   ```

### AWS облікові дані

Налаштуй AWS credentials:

```bash
aws configure --profile <your_profile>
# Введи: AWS Access Key ID, Secret Access Key, region
```

Або створи файл `~/.aws/credentials`:

```ini
[<your_profile>]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY
region = eu-central-1
```

## 🛠️ Налаштування

### 1. Створи S3 bucket для Terraform state

```bash
aws s3 mb s3://my-tf-state-mlops --region eu-central-1 --profile <your_profile>

# Увімкни версіонування
aws s3api put-bucket-versioning \
  --bucket my-tf-state-mlops \
  --versioning-configuration Status=Enabled \
  --profile <your_profile>

# Увімкни шифрування
aws s3api put-bucket-encryption \
  --bucket my-tf-state-mlops \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}' \
  --profile <your_profile>
```

### 2. Створи DynamoDB таблицю для state locking

```bash
aws dynamodb create-table \
  --table-name tf-locks-mlops \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region eu-central-1 \
  --profile <your_profile>
```

### 3. Налаштуй змінні оточення

Створи файл `terraform.tfvars` у корені проєкту:

```hcl
aws_region  = "eu-central-1"
aws_profile = "<your_profile>"
cluster_name = "mlops-eks-dev"
```

## 📝 Конфігурація

### Файли для редагування

**1. `vpc/backend.tf`** - заміни значення:

```hcl
terraform {
  backend "s3" {
    bucket         = "my-tf-state-mlops"     # Твій S3 bucket
    key            = "vpc/terraform.tfstate"
    region         = "eu-central-1"        # Твій AWS region
    dynamodb_table = "tf-locks-mlops"       # Твоя DynamoDB таблиця
    encrypt        = true
    profile        = "<your_profile>"       # Твій AWS profile
  }
}
```

**2. `eks/backend.tf`** - заміни значення:

```hcl
terraform {
  backend "s3" {
    bucket         = "my-tf-state-mlops"     # Твій S3 bucket
    key            = "eks/terraform.tfstate"
    region         = "eu-central-1"        # Твій AWS region
    dynamodb_table = "tf-locks-mlops"       # Твоя DynamoDB таблиця
    encrypt        = true
    profile        = "<your_profile>"       # Твій AWS profile
  }
}
```

**3. `eks/main.tf`** - заміни значення (рядки 5, 7):

```hcl
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket  = "my-tf-state-mlops"     # Твій S3 bucket
    key     = "vpc/terraform.tfstate"
    region  = "eu-central-1"          # Твій AWS region
    profile = var.aws_profile
  }
}
```

**4. Налаштуй ноди** (за потреби) в `eks/main.tf`:

- CPU nodes: `t3.medium` (рядок 26)
- GPU nodes: `g4dn.xlarge` (рядок 39)
- Розміри кластерів: `desired_size`, `min_size`, `max_size`

## 🚀 Запуск

### Крок 1: Ініціалізація VPC модуля

```bash
cd vpc
terraform init
terraform plan
terraform apply
```

### Крок 2: Ініціалізація EKS модуля

```bash
cd ../eks
terraform init
terraform plan
terraform apply
```

### Перевірка стану

```bash
# Подивитися outputs VPC
cd vpc
terraform output

# Подивитися outputs EKS
cd ../eks
terraform output
```

### Підключення до кластера

```bash
# Отримай kubeconfig
aws eks update-kubeconfig --name mlops-eks-dev --region eu-central-1 --profile <your_profile>

# Перевір поди
kubectl get nodes

# Перевір системні поди
kubectl get pods -n kube-system
```

## 📊 Структура проєкту

```
lesson-5-6/
├── main.tf              # Root модуль - VPC + EKS
├── variables.tf         # Root змінні
├── terraform.tf         # Terraform конфігурація
├── outputs.tf           # Root outputs
├── terraform.tfvars     # Змінні (створ себе)
│
├── vpc/                 # VPC модуль
│   ├── main.tf          # VPC конфігурація
│   ├── backend.tf       # S3 backend для VPC
│   ├── variables.tf     # VPC змінні
│   ├── outputs.tf       # VPC outputs
│   └── terraform.tf     # Provider конфігурація
│
└── eks/                 # EKS модуль
    ├── main.tf          # EKS конфігурація + ноди
    ├── backend.tf       # S3 backend для EKS
    ├── variables.tf     # EKS змінні
    ├── outputs.tf       # EKS outputs
    └── terraform.tf     # Provider конфігурація
```

## 🧹 Видалення

```bash
# Видалити EKS кластер
cd eks
terraform destroy

# Видалити VPC
cd ../vpc
terraform destroy
```

## 💰 Вартість

Орієнтовна вартість на місяць (eu-central-1):

- VPC з NAT Gateway: ~$35/місяць
- EKS Control Plane: ~$72/місяць
- t3.medium nodes (2 шт): ~$60/місяць
- g4dn.xlarge nodes (1 шт): ~$320/місяць
- **Разом: ~$487/місяць**

💡 **Порада:** Використовуй SPOT instances (вже налаштовано) для економії до 70%.

## 🔍 Корисні команди

```bash
# Перевірити синтаксис
terraform fmt -recursive -check

# Автоматично виправити форматування
terraform fmt -recursive

# Валідація конфігурації
terraform validate

# Переглянути план змін
terraform plan -out=tfplan

# Застосувати план
terraform apply tfplan

# Переглянути outputs
terraform output -json
```

## 📞 Підтримка

Якщо виникли проблеми:

1. Перевір AWS credentials: `aws sts get-caller-identity --profile <your_profile>`
2. Перевір права доступу до S3 і DynamoDB
3. Перевір лог: `terraform plan -detailed-exitcode`

## ⚠️ Важливо

- Ніколи не коміть файли `terraform.tfvars` з реальними credentials
- Зберігай `.tfstate` файли безпечно в S3 з шифруванням
- Використовуй state locking для уникнення конфліктів
- Коли працюєш з team - обов'язково використовуй remote state в S3
