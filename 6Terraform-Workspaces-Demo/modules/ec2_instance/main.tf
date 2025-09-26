provider "aws" {
    region = "eu-north-1"
}

variable "ami" {
  description = "this is AMI for the instance"
}
variable "instance_type" {
  description = "this is instance_type for the instance"
}
variable "subnet_id" {
  description = "this is subnet_id for the instance"
}
resource "aws_instance" "example" {
  ami = var.ami
  instance_type = var.instance_type
  subnet_id = var.subnet_id
}