# Terraform Commands Cheat Sheet

## 1. Initialization
- `terraform init` → Initializes a Terraform working directory, downloads providers, and prepares backend.

## 2. Planning & Preview
- `terraform plan` → Shows what Terraform will do before applying changes.
- `terraform show` → Shows the current state or plan details.

## 3. Apply Changes
- `terraform apply` → Applies changes to reach the desired state.
- `terraform apply -auto-approve` → Applies without asking for confirmation.

## 4. Destroy
- `terraform destroy` → Destroys all resources managed by Terraform.
- `terraform destroy -auto-approve` → Destroys without confirmation prompt.

## 5. State Management
- `terraform state list` → Lists all resources in the current state.
- `terraform state show <resource>` → Shows detailed state of a resource.
- `terraform state rm <resource>` → Removes a resource from state.
- `terraform state mv <old> <new>` → Moves/renames a resource in the state.

## 6. Formatting & Validation
- `terraform fmt` → Automatically formats Terraform code.
- `terraform validate` → Validates the Terraform configuration syntax.
- `terraform graph` → Generates a visual dependency graph of resources.

## 7. Providers & Versions
- `terraform providers` → Shows providers used in the configuration.
- `terraform version` → Shows Terraform version.

## 8. Workspaces
- `terraform workspace list` → Lists all workspaces.
- `terraform workspace new <name>` → Creates a new workspace.
- `terraform workspace select <name>` → Switches workspace.
- `terraform workspace show` → Shows current workspace.

## 9. Import & Output
- `terraform import <resource> <id>` → Imports an existing resource into Terraform state.
- `terraform output` → Shows outputs defined in the configuration.
- `terraform output -json` → Outputs values in JSON format.