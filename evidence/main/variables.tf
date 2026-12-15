variable "aws_region" {
  description = "The AWS region to deploy the stack into"
  type        = string
  default     = "ap-southeast-1"
}

variable "project_name" {
  description = "Name prefix applied to all created resources"
  type        = string
  default     = "proidhi"
}

variable "environment" {
  description = "The environment tag (dev, prod, etc.)"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Owner tag applied to all resources"
  type        = string
  default     = "platform-team"
}

# --- App-VPC (first VPC) ---

variable "app_vpc_name" {
  description = "The name of the App-VPC"
  type        = string
  default     = "App-VPC"
}

variable "app_vpc_cidr" {
  description = "The CIDR block for the App-VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "app_public_subnet_name" {
  description = "The name of the App-VPC public subnet"
  type        = string
  default     = "App_Public_Subnet"
}

variable "app_public_subnet_cidr" {
  description = "The CIDR block for the App-VPC public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "app_availability_zone" {
  description = "The availability zone for the App-VPC public subnet"
  type        = string
  default     = "ap-southeast-1a"
}

# --- DB-VPC (second VPC) ---

variable "db_vpc_name" {
  description = "The name of the DB-VPC"
  type        = string
  default     = "DB-VPC"
}

variable "db_vpc_cidr" {
  description = "The CIDR block for the DB-VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "db_private_subnet_name" {
  description = "The name of the DB-VPC private subnet"
  type        = string
  default     = "DB_Private_Subnet"
}

variable "db_private_subnet_cidr" {
  description = "The CIDR block for the DB-VPC private subnet"
  type        = string
  default     = "10.1.1.0/24"
}

variable "db_availability_zone" {
  description = "The availability zone for the DB-VPC private subnet"
  type        = string
  default     = "ap-southeast-1a"
}

# --- Security groups ---

variable "app_security_group_name" {
  description = "The name of the App-VPC security group"
  type        = string
  default     = "allow_all_app_vpc"
}

variable "db_security_group_name" {
  description = "The name of the DB-VPC security group"
  type        = string
  default     = "allow_all_db_vpc"
}

variable "ssh_port" {
  description = "The TCP port opened for SSH inbound access"
  type        = number
  default     = 22
}

variable "open_cidr_blocks" {
  description = "CIDR blocks allowed to reach the instances"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "all_traffic_cidr_blocks" {
  description = "CIDR blocks allowed for unrestricted traffic"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_cidr_block" {
  description = "CIDR blocks allowed to reach the instances"
  type        = string
  default     = "0.0.0.0/0"
}

# --- Peering ---

variable "peering_name" {
  description = "The name of the VPC peering connection between App-VPC and DB-VPC"
  type        = string
  default     = "AppVPC-DBVPC-Peering"
}

variable "peering_auto_accept" {
  description = "Whether to automatically accept the VPC peering connection"
  type        = bool
  default     = true
}

# --- Key pair ---

variable "key_name" {
  description = "The name of the EC2 key pair to create and attach"
  type        = string
  default     = "proidhi-devops"
}

variable "public_key_path" {
  description = "Path to the SSH public key used to create the EC2 key pair"
  type        = string
  default     = "~/.ssh/por-lab-key.pub"
}

# --- Instances ---

variable "ami_id" {
  description = "The AMI ID used for both instances"
  type        = string
  default     = "ami-060e277c0d4cce553"
}

variable "app_instance_type" {
  description = "The instance type for the App-VPC instance"
  type        = string
  default     = "t2.micro"

  validation {
    condition     = contains(["t3.micro", "t2.micro"], var.app_instance_type)
    error_message = "Use a free-tier-eligible instance type (t3.micro recommended)."
  }
}

variable "db_instance_type" {
  description = "The instance type for the DB-VPC instance"
  type        = string
  default     = "t2.micro"

  validation {
    condition     = contains(["t3.micro", "t2.micro"], var.db_instance_type)
    error_message = "Use a free-tier-eligible instance type (t3.micro recommended)."
  }
}

variable "app_instance_name" {
  description = "The name of the App-VPC instance"
  type        = string
  default     = "Instance_App_VPC"
}

variable "db_instance_name" {
  description = "The name of the DB-VPC instance"
  type        = string
  default     = "Instance_DB_VPC"
}

variable "app_associate_public_ip_address" {
  description = "Whether the App-VPC instance receives a public IP address"
  type        = bool
  default     = true
}

variable "db_associate_public_ip_address" {
  description = "Whether the DB-VPC instance receives a public IP address"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources"
  type        = map(string)
  default = {
    Project     = "proidhi"
    Environment = "dev"
    Terraform   = "true"
  }
}
