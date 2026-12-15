output "state_bucket_name" {
  description = "The name of the S3 bucket holding Terraform state"
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_arn" {
  description = "The ARN of the S3 bucket holding Terraform state"
  value       = aws_s3_bucket.terraform_state.arn
}

output "state_bucket_region" {
  description = "The region of the S3 bucket holding Terraform state"
  value       = aws_s3_bucket.terraform_state.region
}

output "state_bucket_versioning_status" {
  description = "The versioning status of the Terraform state bucket"
  value       = aws_s3_bucket_versioning.terraform_state_versioning.versioning_configuration[0].status
}

output "lock_table_name" {
  description = "The name of the DynamoDB table used for state locking"
  value       = aws_dynamodb_table.state_lock_table.name
}

output "lock_table_arn" {
  description = "The ARN of the DynamoDB table used for state locking"
  value       = aws_dynamodb_table.state_lock_table.arn
}

output "lock_table_hash_key" {
  description = "The hash key of the DynamoDB table used for state locking"
  value       = aws_dynamodb_table.state_lock_table.hash_key
}

output "backend_s3_config" {
  description = "Ready-to-use S3 backend configuration referencing this bucket and lock table"
  value = {
    bucket         = aws_s3_bucket.terraform_state.id
    region         = var.aws_region
    dynamodb_table = aws_dynamodb_table.state_lock_table.name
    encrypt        = true
  }
}
