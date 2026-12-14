# Create the First Custom VPC App-VPC
resource "aws_vpc" "app_vpc" {
  cidr_block = var.app_vpc_cidr

  tags = merge(var.tags, {
    Name = var.app_vpc_name
  })
}

# Create a Public Subnet for App-VPC
resource "aws_subnet" "app_public_subnet" {
  vpc_id            = aws_vpc.app_vpc.id
  cidr_block        = var.app_public_subnet_cidr
  availability_zone = var.app_availability_zone

  tags = merge(var.tags, {
    Name = var.app_public_subnet_name
  })
}

# Internet Gateway for App-VPC
resource "aws_internet_gateway" "app_igw" {
  vpc_id = aws_vpc.app_vpc.id

  tags = merge(var.tags, {
    Name = "${var.app_vpc_name}_IGW"
  })
}

# Route Table for App-VPC
resource "aws_route_table" "app_route_table" {
  vpc_id = aws_vpc.app_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.app_igw.id
  }

  tags = merge(var.tags, {
    Name = "${var.app_vpc_name}_RouteTable"
  })
}

# Route Table Association for App-VPC
resource "aws_route_table_association" "app_route_table_assoc" {
  subnet_id      = aws_subnet.app_public_subnet.id
  route_table_id = aws_route_table.app_route_table.id
}

# Create the Second Custom VPC DB-VPC
resource "aws_vpc" "db_vpc" {
  cidr_block = var.db_vpc_cidr

  tags = merge(var.tags, {
    Name = var.db_vpc_name
  })
}

# Create a Private Subnet for DB-VPC
resource "aws_subnet" "db_private_subnet" {
  vpc_id            = aws_vpc.db_vpc.id
  cidr_block        = var.db_private_subnet_cidr
  availability_zone = var.db_availability_zone

  tags = merge(var.tags, {
    Name = var.db_private_subnet_name
  })
}

# Route Table for DB-VPC
resource "aws_route_table" "db_route_table" {
  vpc_id = aws_vpc.db_vpc.id

  tags = merge(var.tags, {
    Name = "${var.db_vpc_name}_RouteTable"
  })
}

# Route Table Association for DB-VPC
resource "aws_route_table_association" "db_route_table_assoc" {
  subnet_id      = aws_subnet.db_private_subnet.id
  route_table_id = aws_route_table.db_route_table.id
}

# Security Group for allowing all traffic in App-VPC
resource "aws_security_group" "allow_all_app_vpc" {
  vpc_id      = aws_vpc.app_vpc.id
  name        = var.app_security_group_name
  description = "Allow all traffic for ${var.app_vpc_name}"

  # Allow all inbound traffic
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Allows all protocols
    cidr_blocks = [var.db_vpc_cidr]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Allows all protocols
    cidr_blocks = var.all_traffic_cidr_blocks
  }

  # Allow inbound SSH traffic
  ingress {
    from_port   = var.ssh_port
    to_port     = var.ssh_port
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr_block]
  }

  tags = merge(var.tags, {
    Name = var.app_security_group_name
  })
}

# Security Group for allowing all traffic in DB-VPC
resource "aws_security_group" "allow_all_db_vpc" {
  vpc_id      = aws_vpc.db_vpc.id
  name        = var.db_security_group_name
  description = "Allow all traffic for ${var.db_vpc_name}"

  # Allow all inbound traffic
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Allows all protocols
    cidr_blocks = [var.app_vpc_cidr]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Allows all protocols
    cidr_blocks = var.all_traffic_cidr_blocks
  }

  # Allow inbound SSH traffic
  ingress {
    from_port   = var.ssh_port
    to_port     = var.ssh_port
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr_block]
  }

  tags = merge(var.tags, {
    Name = var.db_security_group_name
  })
}

# Key Pair for EC2 Instances
resource "aws_key_pair" "deployer_key" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.public_key_path))
}

# Launch an EC2 Instance in APP-VPC
resource "aws_instance" "instance_app_vpc" {
  ami                         = var.ami_id
  instance_type               = var.app_instance_type
  subnet_id                   = aws_subnet.app_public_subnet.id
  vpc_security_group_ids      = [aws_security_group.allow_all_app_vpc.id] # Use App-VPC security group
  associate_public_ip_address = var.app_associate_public_ip_address

  key_name = aws_key_pair.deployer_key.key_name # Use the created key

  tags = merge(var.tags, {
    Name = var.app_instance_name
  })
}

# Launch an EC2 Instance in DB-VPC
resource "aws_instance" "instance_db_vpc" {
  ami                         = var.ami_id
  instance_type               = var.db_instance_type
  subnet_id                   = aws_subnet.db_private_subnet.id
  vpc_security_group_ids      = [aws_security_group.allow_all_db_vpc.id] # Use DB-VPC security group
  associate_public_ip_address = var.db_associate_public_ip_address       # No public IP for private subnet

  key_name = aws_key_pair.deployer_key.key_name # Use the created key

  tags = merge(var.tags, {
    Name = var.db_instance_name
  })
}
