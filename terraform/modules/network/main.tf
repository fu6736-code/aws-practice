
locals {
  public_subnets = {
    for key, subnet in var.subnets :
    key => subnet if subnet.tier == "public"
  }

  app_subnets = {
    for key, subnet in var.subnets :
    key => subnet if subnet.tier == "app"
  }

  db_subnets = {
    for key, subnet in var.subnets :
    key => subnet if subnet.tier == "db"
  }

  nat_subnets = {
    for key, subnet in local.public_subnets :
    subnet.az => key if var.enable_nat_gateway
  }
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.env}-vpc"
  }
}

# サブネット
resource "aws_subnet" "main" {
  for_each = var.subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.env}-${each.key}"
    Tier = each.value.tier
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.env}-igw"
  }
}

# Publicルートテーブル
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.env}-rt-public"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  for_each = local.public_subnets

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.public.id
}

# Elastic IP
resource "aws_eip" "nat" {
  for_each = local.nat_subnets

  domain = "vpc"

  tags = {
    Name = "${var.env}-eip-${substr(each.key, -1, 1)}"
  }
}

# NAT Gateway
resource "aws_nat_gateway" "main" {
  for_each = local.nat_subnets

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.main[each.value].id

  depends_on = [aws_internet_gateway.main]

  tags = {
    Name = "${var.env}-nat-${substr(each.key, -1, 1)}"
  }
}

# Private Appルートテーブル
resource "aws_route_table" "app" {
  for_each = local.app_subnets

  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.env}-rt-${each.key}"
  }
}

# NAT Gatewayへのルート
resource "aws_route" "app_internet" {
  for_each = {
    for key, subnet in local.app_subnets :
    key => subnet if var.enable_nat_gateway
  }

  route_table_id         = aws_route_table.app[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[each.value.az].id
}

resource "aws_route_table_association" "app" {
  for_each = local.app_subnets

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.app[each.key].id
}

# Private DBルートテーブル
resource "aws_route_table" "db" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.env}-rt-db"
  }
}

resource "aws_route_table_association" "db" {
  for_each = local.db_subnets

  subnet_id      = aws_subnet.main[each.key].id
  route_table_id = aws_route_table.db.id
}

# S3 Gateway VPC Endpoint
resource "aws_vpc_endpoint" "s3" {
  for_each = var.enable_s3_endpoint ? toset(["s3"]) : toset([])

  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    for rt in aws_route_table.app : rt.id
  ]

  tags = {
    Name = "${var.env}-vpce-s3"
  }
}
