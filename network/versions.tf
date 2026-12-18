terraform {
  required_version = ">= 1.11.0" # the S3 backend's own lock file

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # The bucket, key and Region are given to "terraform init", so this repo holds no account details.
  backend "s3" {}
}

provider "aws" {
  region = var.region

  default_tags {
    tags = merge(var.tags, { Name = var.name })
  }
}
