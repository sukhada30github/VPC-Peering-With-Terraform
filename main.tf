############################################
# STEP 4: CREATE VPCs
############################################
resource "aws_vpc" "vpc1" {
  cidr_block           = var.vpc1_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "VPC-1" }
}

resource "aws_vpc" "vpc2" {
  cidr_block           = var.vpc2_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "VPC-2" }
}

############################################
# STEP 5: CREATE SUBNETS
############################################
resource "aws_subnet" "subnet1" {
  vpc_id                  = aws_vpc.vpc1.id
  cidr_block              = var.subnet1_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = { Name = "Subnet-1" }
}

resource "aws_subnet" "subnet2" {
  vpc_id                  = aws_vpc.vpc2.id
  cidr_block              = var.subnet2_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = { Name = "Subnet-2" }
}

############################################
# STEP 6: CREATE INTERNET GATEWAYS
############################################
resource "aws_internet_gateway" "igw1" {
  vpc_id = aws_vpc.vpc1.id

  tags = { Name = "IGW-1" }
}

resource "aws_internet_gateway" "igw2" {
  vpc_id = aws_vpc.vpc2.id

  tags = { Name = "IGW-2" }
}

############################################
# STEP 7: CREATE ROUTE TABLES
############################################
resource "aws_route_table" "rt1" {
  vpc_id = aws_vpc.vpc1.id

  tags = { Name = "RT-1" }
}

resource "aws_route_table" "rt2" {
  vpc_id = aws_vpc.vpc2.id

  tags = { Name = "RT-2" }
}

############################################
# STEP 8: CREATE VPC PEERING CONNECTION
############################################
resource "aws_vpc_peering_connection" "peer" {
  vpc_id      = aws_vpc.vpc1.id # requester
  peer_vpc_id = aws_vpc.vpc2.id # accepter
  auto_accept = true            # same account + same region

  tags = { Name = "VPC-Peering" }
}

############################################
# STEP 9: ADD ROUTES FOR COMMUNICATION
############################################
# VPC-1 -> VPC-2 traffic goes through the peering connection
resource "aws_route" "route1" {
  route_table_id            = aws_route_table.rt1.id
  destination_cidr_block    = var.vpc2_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

# VPC-2 -> VPC-1 traffic goes through the peering connection
resource "aws_route" "route2" {
  route_table_id            = aws_route_table.rt2.id
  destination_cidr_block    = var.vpc1_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

# Internet access routes (so test EC2s get public IPs you can SSH to)
resource "aws_route" "internet1" {
  route_table_id         = aws_route_table.rt1.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw1.id
}

resource "aws_route" "internet2" {
  route_table_id         = aws_route_table.rt2.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw2.id
}

############################################
# STEP 10: ASSOCIATE ROUTE TABLES
############################################
resource "aws_route_table_association" "a1" {
  subnet_id      = aws_subnet.subnet1.id
  route_table_id = aws_route_table.rt1.id
}

resource "aws_route_table_association" "a2" {
  subnet_id      = aws_subnet.subnet2.id
  route_table_id = aws_route_table.rt2.id
}

############################################
# STEP 16 (BONUS): TEST EC2 INSTANCES + SECURITY GROUPS
############################################
############################################
# FREE TIER: auto-detect an eligible instance type
############################################
data "aws_ec2_instance_types" "free_tier" {
  filter {
    name   = "free-tier-eligible"
    values = ["true"]
  }
  filter {
    name   = "processor-info.supported-architecture"
    values = ["x86_64"]
  }
}

locals {
  free_types = sort(data.aws_ec2_instance_types.free_tier.instance_types)

  auto_instance_type = (
    contains(local.free_types, "t3.micro") ? "t3.micro" :
    contains(local.free_types, "t2.micro") ? "t2.micro" :
    local.free_types[0]
  )

  instance_type = var.instance_type != "" ? var.instance_type : local.auto_instance_type
}

data "aws_ssm_parameter" "al2023" {
  count = var.create_test_instances ? 1 : 0
  name  = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_security_group" "sg1" {
  count       = var.create_test_instances ? 1 : 0
  name        = "vpc1-test-sg"
  description = "SSH from my IP and ICMP from VPC-2"
  vpc_id      = aws_vpc.vpc1.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  ingress {
    description = "ICMP (ping) from VPC-2"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc2_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "VPC-1-SG" }
}

resource "aws_security_group" "sg2" {
  count       = var.create_test_instances ? 1 : 0
  name        = "vpc2-test-sg"
  description = "SSH from my IP and ICMP from VPC-1"
  vpc_id      = aws_vpc.vpc2.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  ingress {
    description = "ICMP (ping) from VPC-1"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc1_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "VPC-2-SG" }
}

resource "aws_instance" "ec2_1" {
  count                  = var.create_test_instances ? 1 : 0
  ami                    = data.aws_ssm_parameter.al2023[0].value
  instance_type          = local.instance_type
  subnet_id              = aws_subnet.subnet1.id
  vpc_security_group_ids = [aws_security_group.sg1[0].id]
  key_name               = var.key_name != "" ? var.key_name : null

  tags = { Name = "EC2-VPC-1" }

  depends_on = [aws_route_table_association.a1]
}

resource "aws_instance" "ec2_2" {
  count                  = var.create_test_instances ? 1 : 0
  ami                    = data.aws_ssm_parameter.al2023[0].value
  instance_type          = local.instance_type
  subnet_id              = aws_subnet.subnet2.id
  vpc_security_group_ids = [aws_security_group.sg2[0].id]
  key_name               = var.key_name != "" ? var.key_name : null

  tags = { Name = "EC2-VPC-2" }

  depends_on = [aws_route_table_association.a2]
}
