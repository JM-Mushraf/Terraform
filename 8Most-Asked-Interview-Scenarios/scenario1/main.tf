provider "aws" {
  region = "eu-north-1"
}

# Import block (attach existing EC2 to Terraform state)
import {
  to = aws_instance.example
  id = "i-0b43eaedb3705741f"
}

resource "aws_instance" "example" {
  ami                                  = "ami-0a716d3f3b16d290c"
  associate_public_ip_address          = true   # ✅ keep this, conflicts with primary_network_interface
  availability_zone                    = "eu-north-1b"
  disable_api_stop                     = false
  disable_api_termination              = false
  ebs_optimized                        = true
  # enable_primary_ipv6                  = null   # ❌ not needed
  force_destroy                        = false
  get_password_data                    = false
  hibernation                          = false
  # host_id                              = null   # ❌ only for Dedicated Hosts
  # host_resource_group_arn              = null   # ❌ not needed
  # iam_instance_profile                 = null   # ❌ only if IAM role attached
  instance_initiated_shutdown_behavior = "stop"
  instance_type                        = "t3.micro"
  # ipv6_address_count                   = 0      # ❌ conflicts with ipv6_addresses
  # ipv6_addresses                       = []     # ❌ conflicts with ipv6_address_count
  key_name                             = "master"
  monitoring                           = false
  # placement_group                      = null   # ❌ not needed
  # placement_partition_number           = 0      # ❌ not needed
  private_ip                           = "172.31.43.59"
  # region                               = "eu-north-1"  # ❌ already defined in provider
  # secondary_private_ips                = []     # ❌ not needed
  security_groups                      = ["launch-wizard-7"] # ⚠️ better use vpc_security_group_ids
  source_dest_check                    = true
  subnet_id                            = "subnet-0619d4186bb348008"

  tags = {
    Name = "master"
  }
  tags_all = {
    Name = "master"
  }

  tenancy                     = "default"
  # user_data                   = null   # ❌ not needed
  # user_data_base64            = null   # ❌ not needed
  # user_data_replace_on_change = null   # ❌ not needed
  # volume_tags                 = null   # ❌ not needed
  vpc_security_group_ids      = ["sg-0d6b491826a8ba46d"]

  capacity_reservation_specification {
    capacity_reservation_preference = "open"
  }

  cpu_options {
    # amd_sev_snp      = null   # ❌ not needed unless AMD SEV-SNP
    core_count       = 1
    threads_per_core = 2
  }

  credit_specification {
    cpu_credits = "unlimited"
  }

  enclave_options {
    enabled = false
  }

  maintenance_options {
    auto_recovery = "default"
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_protocol_ipv6          = "disabled"
    http_put_response_hop_limit = 2
    http_tokens                 = "required"
    instance_metadata_tags      = "disabled"
  }

  # ❌ conflicts with associate_public_ip_address
  # primary_network_interface {
  #   network_interface_id = "eni-0960cfced6d6a3db5"
  # }

  private_dns_name_options {
    enable_resource_name_dns_a_record    = true
    enable_resource_name_dns_aaaa_record = false
    hostname_type                        = "ip-name"
  }

  root_block_device {
    delete_on_termination = true
    encrypted             = false
    iops                  = 3000
    # kms_key_id            = null   # ❌ not needed if no KMS key
    tags                  = {}
    tags_all              = {}
    throughput            = 125
    volume_size           = 8
    volume_type           = "gp3"
  }
}
