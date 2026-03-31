provider "aws" {
  region = "us-east-1"
}

locals {
  username = "lecture-demo"
  week = "6"

  vpc_name              = "Cloud360VPC"
  subnet_name           = "Cloud360PublicSubnet"
  ssm_role_name         = "Cloud360SSMRole"
  instance_pofile_name  = "Cloud360SSMInstanceProfile"
  security_group_name   = "Cloud360SSHSecurityGroup"
  instance_count        = 10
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

data "aws_ami" "amazon_linux_2" {
  most_recent = true

  owners = ["137112412989"]  # Amazon's official owner ID for Amazon Linux

  filter {
    name = "owner-alias"
    values = [ "amazon" ]
  }

  filter {
    name = "name"
    values = [ "al2023-ami-*-x86_64" ]
  }
}

data "aws_security_group" "cloud_360_security_group" {
  name = local.security_group_name
}

resource "tls_private_key" "cloud_360_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "cloud_360_key_pair" {
  key_name   = local.key_pair_name
  public_key = tls_private_key.cloud_360_key.public_key_openssh
}

resource "aws_instance" "db_server" {
  count         = local.instance_count
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.cloud_360_key_pair.key_name

  associate_public_ip_address = true
  subnet_id                   = data.aws_subnet.cloud_360_subnet.id
  iam_instance_profile        = data.aws_iam_instance_profile.cloud_360_instance_profile.name
  vpc_security_group_ids      = [data.aws_security_group.cloud_360_security_group.id]

  user_data = file("${path.module}/cloud-init.sh")

  tags = {
    Name = "${local.username}-${count.index}"
  }
}

resource "local_file" "private_key_pem" {
  content  = tls_private_key.cloud_360_key.private_key_pem
  filename = "${path.module}/cloud360-key.pem"
  file_permission = "0600"
}


output "ip_addresses" {
  value       = aws_instance.db_server[*].public_ip
  description = "List of public IP addresses of the instances"
}

output "private_key_pem" {
  value     = tls_private_key.cloud_360_key.private_key_pem
  sensitive = true
  description = "Private key for SSH access"
}
