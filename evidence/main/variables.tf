variable "aws_region" {
  description = "The AWS region to deploy the state bucket and lock table into"
  type        = string
  default     = "ap-southeast-1"
}

variable "state_bucket_name" {
  description = "The name of the S3 bucket used to store Terraform state"
  type        = string
  default     = "z-tf-state-bucket-poridhi-lab"
}

variable "state_bucket_force_destroy" {
  description = "Whether to allow Terraform to delete a non-empty state bucket"
  type        = bool
  default     = false
}

variable "state_bucket_versioning_status" {
  description = "The versioning status for the state bucket"
  type        = string
  default     = "Enabled"

  validation {
    condition     = contains(["Enabled", "Suspended"], var.state_bucket_versioning_status)
    error_message = "state_bucket_versioning_status must be either \"Enabled\" or \"Suspended\"."
  }
}

variable "lock_table_name" {
  description = "The name of the DynamoDB table used for Terraform state locking"
  type        = string
  default     = "terraform_state_lock"
}

variable "lock_table_billing_mode" {
  description = "The billing mode for the DynamoDB lock table"
  type        = string
  default     = "PAY_PER_REQUEST"

  validation {
    condition     = contains(["PAY_PER_REQUEST", "PROVISIONED"], var.lock_table_billing_mode)
    error_message = "lock_table_billing_mode must be either \"PAY_PER_REQUEST\" or \"PROVISIONED\"."
  }
}

variable "lock_table_hash_key" {
  description = "The hash key attribute name for the DynamoDB lock table"
  type        = string
  default     = "LockID"
}

variable "lock_table_hash_key_type" {
  description = "The attribute type of the DynamoDB lock table hash key"
  type        = string
  default     = "S"

  validation {
    condition     = contains(["S", "N", "B"], var.lock_table_hash_key_type)
    error_message = "lock_table_hash_key_type must be one of \"S\", \"N\", or \"B\"."
  }
}

variable "tags" {
  description = "Tags applied to the state bucket and lock table"
  type        = map(string)
  default = {
    Project     = "proidhi-lab"
    Environment = "dev"
    Terraform   = "true"
  }
}
