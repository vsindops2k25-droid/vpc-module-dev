
# VPC Resource
resource "aws_vpc" "main" {
  cidr_block       = var.cidr_block
  instance_tenancy = "default"
  enable_dns_hostnames = true   

  tags = merge (
    var.vpc_tags,
    local.common_tags,
    {
    Name = "${local.common_names_suffix}-vpc"
  }
  )

}

# Internet Gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    var.vpc_tags,
    local.common_tags,
    {
    Name = "${local.common_names_suffix}-igw"
  }
  )
}


# Public subnet 
resource "aws_subnet" "public" {
    count = length(var.public_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[count.index]
  map_public_ip_on_launch = true
    availability_zone = local.az_names[count.index]
  tags = merge(
    var.public_subnet_tags,
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-public-${count.index + 1}"
    }
  )
}

# Private subnet 
resource "aws_subnet" "private" {
    count = length(var.private_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[count.index]
   availability_zone = local.az_names[count.index]
  tags = merge(
    var.private_subnet_tags,
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-private-${count.index + 1}"
    }
  )
}

# Database subnet 
resource "aws_subnet" "database" {
    count = length(var.database_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.database_subnet_cidrs[count.index]
   availability_zone = local.az_names[count.index]
  tags = merge(
    var.database_subnet_tags,
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-database-${count.index + 1}"
    }
  )
}

# Route Table for Public Subnets
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
 count = length(var.public_subnet_cidrs)
    tags = merge(
    var.public_subnet_tags,
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-public-${count.index + 1}"
    }
  )

}

# Route Table for Private Subnets
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
 count = length(var.private_subnet_cidrs)
    tags = merge(
    var.private_subnet_tags,
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-private-${count.index + 1}"
    }
  )

}

# Route Table for Database Subnets
resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id
 count = length(var.database_subnet_cidrs)
    tags = merge(
    var.database_subnet_tags,
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-database-${count.index + 1}"
    }
  )

 }

 # Route creation for Public Subnets
resource "aws_route" "public_route" {
  count                   = length(var.public_subnet_cidrs)
  route_table_id         = aws_route_table.public[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.gw.id
}

# route creation for Private Subnets
# (Add NAT Gateway or other routes as needed)
# Need elastic IP and NAT Gateway resources for private subnet routing

resource "aws_eip" "nat" {
    count = length (var.private_subnet_cidrs)
    domain  = "vpc"
    tags = merge (
   
    local.common_tags,
    {
      Name = "${local.common_names_suffix}-eip-${count.index + 1}"
    }
  )
}

# Creating NAT Gateway
resource "aws_nat_gateway" "nat" {
    count = length (var.private_subnet_cidrs)
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = merge (

    local.common_tags,
    {
      Name = "${local.common_names_suffix}-natgateway-${count.index + 1}"
    }
  )
  depends_on = [aws_internet_gateway.gw]  # it must be creaeted after internet gateway
}

# route creation for Private subnets to access internet via NAT Gateway
resource "aws_route" "private_route" {
  count                   = length(var.private_subnet_cidrs)
  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat[count.index].id  
}   

# route creation for Database subnets to access internet via NAT Gateway
resource "aws_route" "database_route" { 
  count                   = length(var.database_subnet_cidrs)
  route_table_id         = aws_route_table.database[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat[count.index].id
}

# Associating Public Subnets with Public Route Table
resource "aws_route_table_association" "public_association" {
  count          = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public[count.index].id
}

# Associating Private Subnets with Private Route Table
resource "aws_route_table_association" "private_association" {
  count          = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}
# Associating Database Subnets with Database Route Table
resource "aws_route_table_association" "database_association" {
  count          = length(var.database_subnet_cidrs)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database[count.index].id
}
