terraform {
  backend "s3" {
    bucket         = "my-tf-state-mlops"     # ← ЗАМІНИТЬ
    key            = "vpc/terraform.tfstate" # окремий key для VPC
    region         = "eu-central-1"          # ← ЗАМІНИТЬ
    dynamodb_table = "tf-locks-mlops"        # ← ЗАМІНИТЬ
    encrypt        = true
    profile        = "<your_profile>" # ← ЗАМІНИТЬ 
  }
}