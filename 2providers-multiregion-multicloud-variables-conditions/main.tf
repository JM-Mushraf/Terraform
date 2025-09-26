provider "aws" {
  region = "eu-north-1"
}

module "ec2_instance" {
  source              = "./modules/ec2_instance"
  ami_value           = "ami-0a716d3f3b16d290c"
  instance_type_value = "t3.micro"
  subnet_id_value     = "subnet-0619d4186bb348008"
}
