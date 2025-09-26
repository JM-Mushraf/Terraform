provider "aws" {
  region = "eu-north-1"
}

resource "aws_instance" "example" {
  ami           = "ami-07c8c1b18ca66bb07"  # replace with the actual ID you get
  instance_type = "t3.micro"
  subnet_id     = "subnet-0619d4186bb348008"
  key_name      = "terraform"
}
