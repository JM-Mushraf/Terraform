provider "aws" {
  region = "eu-north-1"
}

variable "ami" {
  description = "this is AMI for the instance"
}
variable "instance_type" {
  description = "this is instance_type for the instance"
  type = map(string)

  default = {
    "dev" = "t3.micro"
    "stage" = "t3.medium"
    "production" = "t3.xlarge"
  }
}
variable "subnet_id" {
  description = "this is subnet_id for the instance"
}

module "ec2_instance" {
  source = "./modules/ec2_instance"
  ami=var.ami
  instance_type = lookup(var.instance_type,terraform.workspace,"t2.micro")
  subnet_id = var.subnet_id
}