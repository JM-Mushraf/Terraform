provider "aws" {
  region = "eu-north-1"
}

resource "aws_instance" "Mushraf" {
  ami = "ami-0a716d3f3b16d290c"
  instance_type = "t3.micro"
  subnet_id = "subnet-0619d4186bb348008"
}

resource "aws_s3_bucket" "mybucket" {
    bucket = "mushraf-s3-223"
}

resource "aws_dynamodb_table" "terraform_lock" {
    name = "terraform_lock"
    billing_mode = "PAY_PER_REQUEST"
    hash_key = "LockID"

    attribute {
      name = "LockID"
      type = "s"
    }
}