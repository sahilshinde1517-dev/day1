provider "aws" {
  region = "ap-south-1"
}

# VPC
resource "aws_vpc" "Devops_VPC" {
  cidr_block = "171.0.0.0/16"

  tags = {
    Name = "Devops_VPC"
  }
}

# Subnet 1
resource "aws_subnet" "Devops_SUB1" {
  vpc_id     = aws_vpc.Devops_VPC.id
  cidr_block = "171.0.0.0/17"

  tags = {
    Name = "Devops_SUB1"
  }
}

# Subnet 2
resource "aws_subnet" "Devops_SUB2" {
  vpc_id     = aws_vpc.Devops_VPC.id
  cidr_block = "171.0.128.0/18"

  tags = {
    Name = "Devops_SUB2"
  }
}

# Subnet 3
resource "aws_subnet" "Devops_SUB3" {
  vpc_id     = aws_vpc.Devops_VPC.id
  cidr_block = "171.0.192.0/27"

  tags = {
    Name = "Devops_SUB3"
  }
}


# Internet Gateway
resource "aws_internet_gateway" "Devops_IGW" {
  vpc_id = aws_vpc.Devops_VPC.id

  tags = {
    Name = "Devops_IGW"
  }
}

# Route Table
resource "aws_route_table" "Devops_RT" {
  vpc_id = aws_vpc.Devops_VPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.Devops_IGW.id
  }

  tags = {
    Name = "Devops_RT"
  }
}

# Route Table Association
resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.Devops_SUB1.id
  route_table_id = aws_route_table.Devops_RT.id
}

# Security Group
resource "aws_security_group" "Devops_SG" {
  vpc_id = aws_vpc.Devops_VPC.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Devops_SG"
  }
}

# EC2 Instance
resource "aws_instance" "Devops_Instance" {
  ami           = "ami-0f5ee92e2d63afc18"  # Amazon Linux (ap-south-1)
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.Devops_SUB1.id
  vpc_security_group_ids = [aws_security_group.Devops_SG.id]
  associate_public_ip_address = true

 user_data = <<-EOF
#!/bin/bash
yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd
echo "Welcome Sahil DevOps Practical" > /var/www/html/index.html
EOF

  tags = {
    Name = "Devops_Instance"
  }
}

# Output Public IP
output "Public_IP" {
  value = aws_instance.Devops_Instance.public_ip
}