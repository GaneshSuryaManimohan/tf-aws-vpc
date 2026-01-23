data "aws_availability_zones" "zones" {
    state = "available"
}

data "aws_vpc" "default" {
  filter {
    name   = "is-default"
    values = ["true"]
  }
}

data "aws_route_table" "default" {
  vpc_id = data.aws_vpc.default.id
  filter {
    name = "association.main"
    values = ["true"]
  }
}