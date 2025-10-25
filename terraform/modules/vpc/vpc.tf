resource "aws_vpc" "amazona_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "amazona-vpc-${var.environment}"
  }
}
resource "aws_subnet" "amazona_public_subnet" {
  count = var.subnet_count
  vpc_id                  = aws_vpc.amazona_vpc.id
  cidr_block              = "10.0.${count.index}.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.region}${count.index ==0 ? "a" : "b"}"
  tags = {
    Name = "public-subnet-${var.environment}"
  }
}
resource "aws_subnet" "amazona_private_subnet" {
  count = var.subnet_count
  vpc_id                  = aws_vpc.amazona_vpc.id
  cidr_block              = "10.0.${count.index + 100}.0/24"
  map_public_ip_on_launch = false
  availability_zone       = "${var.region}${count.index ==0 ? "a" : "b"}"
  tags = {
    Name = "private-subnet-${var.environment}"
  }
}
resource "aws_internet_gateway" "amazona_igw" {
  vpc_id = aws_vpc.amazona_vpc.id
  tags = {
    Name = "amazona-igw-${var.environment}"
  }
}
resource "aws_route_table" "amazona_public_rt" {
  vpc_id = aws_vpc.amazona_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.amazona_igw.id
  }
  tags = {
    Name = "amazona-public-rt-${var.environment}"
  }
}
resource "aws_route_table_association" "amazona_public_rt_association" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.amazona_public_subnet[count.index].id
  route_table_id = aws_route_table.amazona_public_rt.id
}
resource "aws_eip" "amazona_nat_eip" {
  domain="vpc" 
  tags = {
    Name = "amazona-nat-eip-${var.environment} "
  }
}
resource "aws_nat_gateway" "amazona_nat_gw" {
  allocation_id = aws_eip.amazona_nat_eip.id
  subnet_id     = aws_subnet.amazona_public_subnet[0].id
    tags = {
        Name = "amazona-nat-gw-${var.environment} "
    }
}
resource "aws_route_table" "amazona_private_rt" {
  vpc_id = aws_vpc.amazona_vpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.amazona_nat_gw.id
  }
  tags = {
    Name = "amazona-private-rt-${var.environment} "
  }
}
resource "aws_route_table_association" "amazona_private_rt_association" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.amazona_private_subnet[count.index].id
  route_table_id = aws_route_table.amazona_private_rt.id
}


