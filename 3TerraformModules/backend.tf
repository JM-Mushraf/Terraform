# terraform {
#   backend "s3" {
#     bucket = "mushraf-s3-223"
#     region = "eu-north-1"
#     key = "mushraf/terraform.tfstate"
#     dynamodb_table = "terraform_lock"
#   }
# }
# initially commented after the execution of main.tf file this backend.tf file will be unComented and executed