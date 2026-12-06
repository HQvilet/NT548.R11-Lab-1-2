terraform {
  required_version = ">= 1.10.0"
  required_providers { aws = { source = "hashicorp/aws", version = "~> 5.0" } }

  backend "s3" {
    bucket       = "terraform-backend-s3-107651266549-ap-southeast-2-an"
    region       = "ap-southeast-2"
    key          = "terraform/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
