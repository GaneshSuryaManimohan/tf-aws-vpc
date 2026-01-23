#### Create VPC ####
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  instance_tenancy = "default"
  enable_dns_hostnames = true
  tags = merge(
    var.common_tags,
    var.vpc_tags,
    {
        Name = local.resource_name
    }
  )
}

#### Create Internet Gateway ####
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = merge(
    var.common_tags,
    var.igw_tags,
    {
        Name = "${local.resource_name}-igw"
    }
  )
}

#### Create Public Subnets in 2 AZs ####
resource "aws_subnet" "public" { # first name is public[0], second is public[1]
  count = length(var.public_subnet_cidrs)
  vpc_id = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  map_public_ip_on_launch = true
  tags = merge(
    var.common_tags,
    var.public_subnet_tags,
    {
        Name = "${local.resource_name}-public-${local.az_names[count.index]}"  
        
    }
  )
}

#### Create Private Subnets in 2 AZs ####
resource "aws_subnet" "private" { # first name is private[0], second is private[1]
  count = length(var.private_subnet_cidrs)
  vpc_id = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  map_public_ip_on_launch = false
  tags = merge(
    var.common_tags,
    var.private_subnet_tags,
    {
        Name = "${local.resource_name}-private-${local.az_names[count.index]}"  
        
    }
  )
}

#### Create Database Subnets in 2 AZs ####
resource "aws_subnet" "database" { # first name is database[0], second name is database[1]
  count = length(var.database_subnet_cidrs)
  vpc_id = aws_vpc.main.id
  cidr_block = var.database_subnet_cidrs[count.index]
  availability_zone = local.az_names[count.index]
  map_public_ip_on_launch = false
  tags = merge(
    var.common_tags,
    var.database_subnet_tags,
    {
        Name = "${local.resource_name}-database-${local.az_names[count.index]}"  
        
    }
  )
}

#### Create DB Subnet Group ####
resource "aws_db_subnet_group" "default" {
  name = "${local.resource_name}-db-subnet-group"
  subnet_ids = aws_subnet.database[*].id
  tags = merge(
    var.common_tags,
    {
        Name = "${local.resource_name}-db-subnet-group"
    }
  )
}

#### Allocate Elastic IP for NAT Gateway ####
resource "aws_eip" "nat" {
  domain = "vpc"
}

#### Create NAT Gateway in the first Public Subnet ####
resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat.id
  subnet_id = aws_subnet.public[0].id
  tags = merge(
    var.common_tags,
    var.nat_gateway_tags,
    {
        Name = "${local.resource_name}-nat-gateway"
    }
  )
  depends_on = [ aws_internet_gateway.igw ] # Ensure IGW is created before NAT Gateway, explicit dependency
}

#### Create Public Route Table ####
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  tags = merge( 
    var.common_tags,
    var.public_route_table_tags,
    {
        Name = "${local.resource_name}-public-rt"
    }
  )
}

#### Create Private Route Table ####
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  tags = merge( 
    var.common_tags,
    var.private_route_table_tags,
    {
        Name = "${local.resource_name}-private-rt"
    }
  )
}

#### Create Database Route Table ####
resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id
  tags = merge( 
    var.common_tags,
    var.database_route_table_tags,
    {
        Name = "${local.resource_name}-database-rt"
    }
  )
}

#### Create Route to Internet Gateway in Public Route Table ####
resource "aws_route" "public_internet_access" {
  route_table_id = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.igw.id
}

#### Create Route to NAT Gateway in Private Route Table ####
resource "aws_route" "private_nat_gateway_access" {
  route_table_id = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}

#### Create Route to NAT Gateway in Database Route Table ####
resource "aws_route" "database_nat_gateway_access" {
  route_table_id = aws_route_table.database.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}

#### Associate Public Subnets with Public Route Table ####
resource "aws_route_table_association" "public_subnet_association" {
  count = length(var.public_subnet_cidrs)
  subnet_id = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

#### Associate Private Subnets with Private Route Table ####
resource "aws_route_table_association" "private_subnet_association" {
  count = length(var.private_subnet_cidrs)
  subnet_id = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

#### Associate Database Subnets with Database Route Table ####
resource "aws_route_table_association" "database_subnet_association" {
  count = length(var.database_subnet_cidrs)
  subnet_id = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}