terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.28.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_dynamodb_table" "state_lock_table" {
  name         = var.lock_table_name
  billing_mode = var.lock_table_billing_mode
  hash_key     = var.lock_table_hash_key

  attribute {
    name = var.lock_table_hash_key
    type = var.lock_table_hash_key_type
  }

  tags = var.tags
}

resource "aws_s3_bucket" "terraform_state" {
  bucket        = var.state_bucket_name
  force_destroy = var.state_bucket_force_destroy

  tags = var.tags
}

resource "aws_s3_bucket_versioning" "terraform_state_versioning" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = var.state_bucket_versioning_status
  }
}
