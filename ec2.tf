############################################
# STEP 16: 2 FREE-TIER EC2 INSTANCES (one in each VPC)
# They can reach each other (ping + SSH) through the VPC Peering.
############################################

# --- Auto-detect a Free Tier eligible instance type for your account/region ---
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

# --- Latest Amazon Linux 2023 AMI ---
data "aws_ssm_parameter" "al2023" {
  count = var.create_test_instances ? 1 : 0
  name  = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# --- Security Group for EC2 in VPC-1 ---
resource "aws_security_group" "sg1" {
  count       = var.create_test_instances ? 1 : 0
  name        = "vpc1-test-sg"
  description = "SSH from my IP; SSH + ping from VPC-2"
  vpc_id      = aws_vpc.vpc1.id

  ingress {
    description = "SSH from my IP / EC2 Instance Connect"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  ingress {
    description = "SSH from VPC-2 (over peering)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc2_cidr]
  }

  ingress {
    description = "Ping (ICMP) from VPC-2"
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

# --- Security Group for EC2 in VPC-2 ---
resource "aws_security_group" "sg2" {
  count       = var.create_test_instances ? 1 : 0
  name        = "vpc2-test-sg"
  description = "SSH from my IP; SSH + ping from VPC-1"
  vpc_id      = aws_vpc.vpc2.id

  ingress {
    description = "SSH from my IP / EC2 Instance Connect"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  ingress {
    description = "SSH from VPC-1 (over peering)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.vpc1_cidr]
  }

  ingress {
    description = "Ping (ICMP) from VPC-1"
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

# --- EC2 #1 in VPC-1 / Subnet-1 ---
resource "aws_instance" "ec2_1" {
  count                  = var.create_test_instances ? 1 : 0
  ami                    = data.aws_ssm_parameter.al2023[0].value
  instance_type          = local.instance_type
  subnet_id              = aws_subnet.subnet1.id
  vpc_security_group_ids = [aws_security_group.sg1[0].id]
  key_name               = var.key_name != "" ? var.key_name : null

  tags = { Name = "EC2-VPC-1" }

  depends_on = [aws_route_table_association.a1, aws_route.internet1]
}

# --- EC2 #2 in VPC-2 / Subnet-2 ---
resource "aws_instance" "ec2_2" {
  count                  = var.create_test_instances ? 1 : 0
  ami                    = data.aws_ssm_parameter.al2023[0].value
  instance_type          = local.instance_type
  subnet_id              = aws_subnet.subnet2.id
  vpc_security_group_ids = [aws_security_group.sg2[0].id]
  key_name               = var.key_name != "" ? var.key_name : null

  tags = { Name = "EC2-VPC-2" }

  depends_on = [aws_route_table_association.a2, aws_route.internet2]
}
