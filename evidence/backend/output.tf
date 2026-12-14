output "app_vpc_id" {
  description = "The ID of the App-VPC"
  value       = aws_vpc.app_vpc.id
}

output "app_vpc_cidr" {
  description = "The CIDR block of the App-VPC"
  value       = aws_vpc.app_vpc.cidr_block
}

output "app_public_subnet_id" {
  description = "The ID of the App-VPC public subnet"
  value       = aws_subnet.app_public_subnet.id
}

output "app_igw_id" {
  description = "The ID of the App-VPC internet gateway"
  value       = aws_internet_gateway.app_igw.id
}

output "app_route_table_id" {
  description = "The ID of the App-VPC route table"
  value       = aws_route_table.app_route_table.id
}

output "db_vpc_id" {
  description = "The ID of the DB-VPC"
  value       = aws_vpc.db_vpc.id
}

output "db_vpc_cidr" {
  description = "The CIDR block of the DB-VPC"
  value       = aws_vpc.db_vpc.cidr_block
}

output "db_private_subnet_id" {
  description = "The ID of the DB-VPC private subnet"
  value       = aws_subnet.db_private_subnet.id
}

output "db_route_table_id" {
  description = "The ID of the DB-VPC route table"
  value       = aws_route_table.db_route_table.id
}

output "app_security_group_id" {
  description = "The ID of the App-VPC security group"
  value       = aws_security_group.allow_all_app_vpc.id
}

output "db_security_group_id" {
  description = "The ID of the DB-VPC security group"
  value       = aws_security_group.allow_all_db_vpc.id
}

output "peering_connection_id" {
  description = "The ID of the VPC peering connection between App-VPC and DB-VPC"
  value       = aws_vpc_peering_connection.vpc_peering.id
}

output "peering_status" {
  description = "The status of the VPC peering connection"
  value       = aws_vpc_peering_connection.vpc_peering.accept_status
}

output "key_pair_name" {
  description = "The name of the EC2 key pair"
  value       = aws_key_pair.deployer_key.key_name
}

output "app_instance_id" {
  description = "The ID of the App-VPC instance"
  value       = aws_instance.instance_app_vpc.id
}

output "app_instance_private_ip" {
  description = "The private IP of the App-VPC instance"
  value       = aws_instance.instance_app_vpc.private_ip
}

output "app_instance_public_ip" {
  description = "The public IP of the App-VPC instance"
  value       = aws_instance.instance_app_vpc.public_ip
}

output "db_instance_id" {
  description = "The ID of the DB-VPC instance"
  value       = aws_instance.instance_db_vpc.id
}

output "db_instance_private_ip" {
  description = "The private IP of the DB-VPC instance"
  value       = aws_instance.instance_db_vpc.private_ip
}

output "db_instance_public_ip" {
  description = "The public IP of the DB-VPC instance (null unless a public IP was assigned)"
  value       = aws_instance.instance_db_vpc.public_ip
}
