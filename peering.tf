resource "aws_vpc_peering_connection" "peering" {
  count = var.is_peering_required ? 1 : 0
  vpc_id = aws_vpc.main.id # this is the requester VPC
  peer_vpc_id = var.target_vpc_id == "" ? data.aws_vpc.default.id : var.target_vpc_id # this is accepter VPC and the default VPC is used if no target_vpc_id is provided
  auto_accept = var.target_vpc_id == "" ? true : false # auto accept the peering request, this works only if both VPCs are in the same AWS account
  tags = merge(
    var.common_tags,
    var.vpc_peering_tags,
    {
        Name = "${local.resource_name}-peering"
    }
  )
}

#### Create Route in Public Route Table to route traffic to Peered VPC ####
resource "aws_route" "public_route_to_peer" {
  count = var.is_peering_required && var.target_vpc_id == "" ? 1 : 0
  route_table_id = aws_route_table.public.id
  destination_cidr_block = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.peering[0].id
}

#### Create Route in Private Route Table to route traffic to Peered VPC ####
resource "aws_route" "private_route_to_peer" {
  count = var.is_peering_required && var.target_vpc_id == "" ? 1 : 0
  route_table_id = aws_route_table.private.id
  destination_cidr_block = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.peering[0].id
}

#### Create Route in Database Route Table to route traffic to Peered VPC ####
resource "aws_route" "database_route_to_peer" {
  count = var.is_peering_required && var.target_vpc_id == "" ? 1 : 0
  route_table_id = aws_route_table.database.id
  destination_cidr_block = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.peering[0].id
}

resource "aws_route" "default_route_to_peer" {
  count = var.is_peering_required && var.target_vpc_id == "" ? 1 : 0
  route_table_id = data.aws_route_table.default.id
  destination_cidr_block = var.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peering[0].id
  
}