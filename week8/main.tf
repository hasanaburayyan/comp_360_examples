provider "aws" {
  region = "us-east-1"
}

locals {
  username = "lecture-demo"
  week = "8"

  vpc_name              = "Cloud360VPC"
  subnet_name           = "Cloud360PublicSubnet"
  ssm_role_name         = "Cloud360SSMRole"
  instance_pofile_name  = "Cloud360SSMInstanceProfile"
  security_group_name   = "Cloud360SSHSecurityGroup"
  instance_count        = 3
  key_pair_name         = "cloud360-keypair"
}

data "aws_vpc" "cloud_360_vpc" {
  filter {
    name   = "tag:Name"
    values = [local.vpc_name]
  }
}

data "aws_iam_instance_profile" "cloud_360_instance_profile" {
  name = local.instance_pofile_name
}

data "aws_subnet" "cloud_360_subnet" {
  vpc_id = data.aws_vpc.cloud_360_vpc.id

  filter {
    name   = "tag:Name"
    values = [local.subnet_name]
  }
}

data "aws_ami" "ubuntu_ami" {
  most_recent = true

  owners = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_security_group" "cloud_360_security_group" {
  name = local.security_group_name
}

resource "aws_security_group" "demo_sg" {
  name        = "demo-sg"
  description = "Allow SSH and HTTP"
  vpc_id = data.aws_vpc.cloud_360_vpc.id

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

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8140
    to_port     = 8140
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "tls_private_key" "cloud_360_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "cloud_360_key_pair" {
  key_name   = local.key_pair_name
  public_key = tls_private_key.cloud_360_key.public_key_openssh
}

resource "aws_instance" "manager" {
  ami           = data.aws_ami.ubuntu_ami.id
  instance_type = "t2.medium"
  key_name      = aws_key_pair.cloud_360_key_pair.key_name

  associate_public_ip_address = true
  subnet_id                   = data.aws_subnet.cloud_360_subnet.id
  iam_instance_profile        = data.aws_iam_instance_profile.cloud_360_instance_profile.name
  vpc_security_group_ids      = [aws_security_group.demo_sg.id]

  tags = {
    Name = "manager-instance"
  }
}

resource "aws_instance" "node" {
  count                         = 2
  ami                           = data.aws_ami.ubuntu_ami.id
  instance_type                 = "t2.micro"
  key_name                      = aws_key_pair.cloud_360_key_pair.key_name
  associate_public_ip_address   = true
  subnet_id                     = data.aws_subnet.cloud_360_subnet.id
  iam_instance_profile          = data.aws_iam_instance_profile.cloud_360_instance_profile.name
  vpc_security_group_ids        = [aws_security_group.demo_sg.id]

  tags = {
    Name = "node-${count.index + 1}"
  }
}


resource "local_file" "private_key_pem" {
  content  = tls_private_key.cloud_360_key.private_key_pem
  filename = "${path.module}/cloud360-key.pem"
  file_permission = "0600"
}

output "manager_ip" {
  value       = aws_instance.manager[*].public_ip
  description = "Public IP address of the manager instance"
}

output "node_ips" {
  value       = aws_instance.node[*].public_ip
  description = "Public IP address of the node instances"
}

output "private_key_pem" {
  value     = tls_private_key.cloud_360_key.private_key_pem
  sensitive = true
  description = "Private key for SSH access"
}
