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