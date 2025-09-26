# Import Existing AWS EC2 Instance into Terraform

## Steps

1. **Create `main.tf` with provider and temporary import block**  
   Define the AWS provider and a temporary import block to fetch the existing EC2 instance configuration.

```hcl
provider "aws" {
  region = "eu-north-1"
}

# Temporary import block (to fetch existing instance configuration)
import {
  to = aws_instance.example
  id = "i-0b43eaedb3705741f" # Replace with your EC2 instance ID
}

# Sample cleaned EC2 block (add after step 2, replace placeholder values)
resource "aws_instance" "example" {
  ami           = "ami-12345678" # Replace with your AMI ID
  instance_type = "t3.micro"
  subnet_id     = "subnet-12345678" # Replace with your subnet ID
  vpc_security_group_ids = ["sg-12345678"] # Replace with your security group ID
  key_name      = "my-key" # Replace with your key pair name
  tags = {
    Name = "example-instance"
  }

  # Commented out conflicting attributes
  # primary_network_interface_id = "eni-12345678"
  # ipv6_address_count = 1
  # ipv6_addresses = []
}
```

**Command to initialize Terraform** (run in the directory containing `main.tf`):
```bash
terraform init
```

2. **Generate configuration for the existing instance**  
   Run the following command to generate the configuration for the existing EC2 instance.

**Command**:
```bash
terraform plan -generate-config-out=generated_resources.tf
```

- This creates a `generated_resources.tf` file with the instance configuration.
- Copy the content of `generated_resources.tf` into `main.tf`, replacing the sample `aws_instance` block.
- Delete `generated_resources.tf`.
- In `main.tf`, comment out conflicting attributes (e.g., `primary_network_interface`, `ipv6_address_count` vs `ipv6_addresses`, duplicate `region`).
- Comment out the **import block** in `main.tf` as it’s no longer needed.

3. **Import the AWS instance into Terraform state**  
   Associate the resource block in `main.tf` with the existing EC2 instance.

**Command**:
```bash
terraform import aws_instance.example i-0b43eaedb3705741f
```

4. **Verify the configuration**  
   Check if Terraform recognizes the instance correctly without proposing changes.

**Command**:
```bash
terraform plan
```

- If correct, Terraform shows **no changes**.
- If differences appear, comment or remove optional/default attributes in `main.tf` until the plan shows no changes.

## Notes

- The `import {}` block is only for config generation; remove it after use.
- Minimal required attributes for `aws_instance`:
  - `ami`
  - `instance_type`
  - `subnet_id` or `availability_zone`
  - `vpc_security_group_ids`
  - `key_name` (if SSH access is needed)
  - `tags` (optional but recommended)

After these steps, your EC2 instance is fully managed by Terraform.