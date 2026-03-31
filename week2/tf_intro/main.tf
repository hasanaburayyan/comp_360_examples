provider "aws" {
  region = "us-east-1"
}

## Create a EC2 instance that can be pinged from the internet

# lookup the vpc that exists by its name
data "aws_vpc" "my_vpc" {
  filter {
    name = "tag:Name"
    values = ["Cloud360VPC"]
  }
}

# lookup on the subnets
data "aws_subnets" "my_public_subnets" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.my_vpc.id]
  }
}

# Select the first subnet
data "aws_subnet" "selected" {
  id = data.aws_subnets.my_public_subnets.ids[0]
}

# Create the security we plan on using
resource "aws_security_group" "allow_ping" {
  name = "my-ping-group"
  description = "this security allows users to ping from anywhere on the internet"
  vpc_id = data.aws_vpc.my_vpc.id

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "example_vm" {
  ami = "ami-0c02fb55956c7d316"
  instance_type = "t2.micro"
  subnet_id = data.aws_subnet.selected.id
  vpc_security_group_ids = [aws_security_group.allow_ping.id]
  associate_public_ip_address = true

  tags = {
    Name = "pingable-instance"
  }
}


output "my_ping_ip" {
  value = aws_instance.example_vm.public_ip
}

# resource "aws_instance" "example_vm_2" {
#   ami = "ami-0c02fb55956c7d316"
#   instance_type = "t2.micro"
#   subnet_id = data.aws_subnet.selected.id
#   vpc_security_group_ids = [aws_security_group.allow_ping.id]
#   associate_public_ip_address = true

#   tags = {
#     Name = "pingable-instance-2"
#   }
# }

# output "my_ping_ip_2" {
#   value = aws_instance.example_vm_2.public_ip
# }