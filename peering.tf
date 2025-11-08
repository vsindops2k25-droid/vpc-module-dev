resource "aws_vpc_peering_connection" "default" {
  count = var.is_peering_required ? 1 : 0 # Set to 1 to enable VPC peering. 0 indicates disabled.
  peer_vpc_id = data.aws_vpc.default.id  # acceptor VPC ID
  vpc_id      = aws_vpc.main.id
  
  accepter {
    allow_remote_vpc_dns_resolution = true
  }
requester {
    allow_remote_vpc_dns_resolution = true
  }

  auto_accept = true

  tags = merge(
    var.vpc_tags,
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-default-peering"
    }
  )
}

# Public Peering
resource "aws_route" "public_peering"{
  count = var.is_peering_required ? 1 : 0 # Set to 1 to enable VPC peering. 0 indicates disabled.
  route_table_id = aws_route_table.public[count.index].id
  destination_cidr_block = data.aws_vpc.default.cidr_block

    vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}

# Default Peering
resource "aws_route" "default_peering"{
  count = var.is_peering_required ? 1 : 0 # Set to 1 to enable VPC peering. 0 indicates disabled.
  route_table_id = data.aws_route_table.main.id
  destination_cidr_block = var.cidr_block

    vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}   

