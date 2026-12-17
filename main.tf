
# Find available Availability Zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Find the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Generate a random suffix for globally unique resource names
resource "random_id" "suffix" {
  byte_length = 4
}

# Common project settings
locals {
  common_tags = {
    Project     = var.project_name
    Environment = "lab"
    ManagedBy   = "Terraform"
  }

  subnet_cidrs = [
    "10.40.1.0/24",
    "10.40.2.0/24"
  ]
}

# Create the VPC
resource "aws_vpc" "lab4" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-vpc"
  })
}

# Create Internet Gateway
resource "aws_internet_gateway" "lab4" {
  vpc_id = aws_vpc.lab4.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-igw"
  })
}

# Create two subnets in different Availability Zones
resource "aws_subnet" "app" {
  count                   = 2
  vpc_id                  = aws_vpc.lab4.id
  cidr_block              = local.subnet_cidrs[count.index]
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-app-${count.index + 1}"
    Tier = "app-training"
  })
}

# Create public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.lab4.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-rt"
  })
}

# Route internet traffic through Internet Gateway
resource "aws_route" "internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.lab4.id
}

# Associate both subnets with the public route table
resource "aws_route_table_association" "app" {
  count          = 2
  subnet_id      = aws_subnet.app[count.index].id
  route_table_id = aws_route_table.public.id
}
