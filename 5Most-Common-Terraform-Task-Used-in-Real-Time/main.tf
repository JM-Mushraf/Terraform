# Define the AWS provider configuration.
provider "aws" {
  region = "eu-north-1"  # Helsinki
}

# VPC CIDR
variable "cidr" {
  default = "10.0.0.0/16"
}

# Key pair for SSH
resource "aws_key_pair" "example" {
  key_name   = "terraform-demo"
  public_key = file("~/.ssh/id_ed25519.pub")  # Ensure you have generated ssh key
}

# VPC
resource "aws_vpc" "myvpc" {
  cidr_block = var.cidr
  tags = {
    Name = "terraform-vpc"
  }
}

# Subnet
resource "aws_subnet" "sub1" {
  vpc_id                  = aws_vpc.myvpc.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "terraform-subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.myvpc.id
  tags = {
    Name = "terraform-igw"
  }
}

# Route Table
resource "aws_route_table" "RT" {
  vpc_id = aws_vpc.myvpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "terraform-rt"
  }
}

# Associate Route Table with Subnet
resource "aws_route_table_association" "rta1" {
  subnet_id      = aws_subnet.sub1.id
  route_table_id = aws_route_table.RT.id
}

# Security Group
resource "aws_security_group" "webSg" {
  name   = "web-sg"
  vpc_id = aws_vpc.myvpc.id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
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
    Name = "web-sg"
  }
}

# EC2 Instance
resource "aws_instance" "server" {
  ami                    = "ami-0a716d3f3b16d290c"  # Ubuntu 22.04 LTS (eu-north-1)
  instance_type          = "t3.micro"
  key_name               = aws_key_pair.example.key_name
  vpc_security_group_ids = [aws_security_group.webSg.id]
  subnet_id              = aws_subnet.sub1.id
  associate_public_ip_address = true

  tags = {
    Name = "flask-server"
  }

  # Connection settings
  connection {
    type        = "ssh"
    user        = "ubuntu"
    private_key = file("~/.ssh/id_ed25519")
    host        = self.public_ip
  }

  # Copy app.py to the instance
  provisioner "file" {
    source      = "app.py"
    destination = "/home/ubuntu/app.py"
  }

  # Install dependencies & start app
  provisioner "remote-exec" {
    inline = [
      "echo 'Hello from the remote instance!'",
      "sudo apt-get update -y",
      "sudo apt-get install -y python3-pip python3-venv",
      "cd /home/ubuntu",
      "python3 -m venv venv",
      "source venv/bin/activate && pip install flask",
      # Run Flask app in background on 0.0.0.0:80
      "nohup sudo venv/bin/python app.py > app.log 2>&1 &"
    ]
  }
}
