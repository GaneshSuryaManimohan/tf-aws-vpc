# TF AWS VPC Module - Variables
variable "project_name" {
  type = string
}

variable "environment" {
  type = string
  default = "dev"
}

variable "common_tags" {
  type = map
}

variable "vpc_cidr" {
  type = string
  default = "10.0.0.0/16"
}

variable "vpc_tags" {
  type = map
  default = {}
}

#### Tags for Internet Gateway
variable "igw_tags" {
  type = map
  default = {}
}

#### Public Subnet CIDRs
variable "public_subnet_cidrs" {
  type = list
  validation {
    condition = length(var.public_subnet_cidrs) == 2
    error_message = "Please enter 2 valid public subnet CIDRs"
  }
}

#### Tags for Public Subnets
variable "public_subnet_tags" {
  type = map
  default = {}
}

#### Private Subnet CIDRs
variable "private_subnet_cidrs" {
  type = list
  validation {
    condition = length(var.private_subnet_cidrs) == 2
    error_message = "Please enter 2 valid private subnet CIDRs"
  }
}

#### Tags for Private Subnets
variable "private_subnet_tags" {
  type = map
  default = {}
}

#### Database Subnet CIDRs
variable "database_subnet_cidrs" {
  type = list
  validation {
    condition = length(var.database_subnet_cidrs) == 2
    error_message = "Please enter 2 valid database subnet CIDRs"
  }
}

#### Tags for Database Subnets
variable "database_subnet_tags" {
  type = map
  default = {}
}

#### Tags for NAT Gateway
variable "nat_gateway_tags" {
  type = map
  default = {}
}

#### Tags for Public Route Table
variable "public_route_table_tags" {
  type = map
  default = {}
}

#### Tags for Private Route Table
variable "private_route_table_tags" {
  type = map
  default = {}
}

#### Tags for Database Route Table
variable "database_route_table_tags" {
  type = map
  default = {}
}

#### VPC Peering Variables ####
variable "is_peering_required" {
  type = bool
  default = false
}

variable "target_vpc_id" {
  type = string
  default = ""
}

variable "vpc_peering_tags" {
  type = map
  default = {}
}