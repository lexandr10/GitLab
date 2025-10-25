# Terraform: ArgoCD інсталяція через Helm


> Безпечна конфігурація: бекенд за замовчуванням не активований. Для запуску потрібно перейменувати `backend.s3.example` → `backend.tf` і підставити свої значення.


## Порядок дій 
```bash
cd terraform/argocd
terraform init
terraform apply -auto-approve \
-var="aws_profile=<profile>" \
-var="aws_region=<region>" \
-var="k8s_cluster_name=<eks-name>" \
-var="argocd_namespace=infra-tools"


kubectl get pods -n infra-tools

### `terraform/argocd/backend.s3.example`
```hcl
terraform {
backend "s3" {
bucket = "REPLACE_ME_tf_state_bucket"
key = "argocd/terraform.tfstate"
region = "REPLACE_ME_region"
dynamodb_table = "REPLACE_ME_tf_locks_table"
encrypt = true
profile = "REPLACE_ME_aws_profile"
}
}

