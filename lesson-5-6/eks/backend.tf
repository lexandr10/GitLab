terraform {
  backend "s3" {
    bucket         = "my-tf-state-mlops"     # ← ЗАМІНИТЬ
    key            = "eks/terraform.tfstate" # окремий key для EKS
    region         = "eu-central-1"          # ← ЗАМІНИТЬ
    dynamodb_table = "tf-locks-mlops"        # ← ЗАМІНИТЬ
    encrypt        = true
    profile        = "<your_profile>" # ← ЗАМІНИТЬ
  }
}