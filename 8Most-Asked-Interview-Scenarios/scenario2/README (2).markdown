# Managing Terraform Drift for AWS EC2 Instances

## Overview
Drift occurs when the actual state of infrastructure (e.g., an AWS EC2 instance) differs from the configuration defined in Terraform. This can happen due to manual changes, API updates, or other external modifications. Below are two methods to detect and handle drift for an EC2 instance managed by Terraform.

## Method 1: Using `terraform refresh` with a Cron Job

### Steps
1. **Run `terraform refresh` to detect drift**  
   This command updates the Terraform state file to reflect the current state of the infrastructure without applying changes.

   **Command**:
   ```bash
   terraform refresh
   ```

2. **Inspect differences**  
   Run a plan to see if the state aligns with your configuration.

   **Command**:
   ```bash
   terraform plan
   ```

   - If drift is detected, Terraform will show differences between the state and `main.tf`.
   - Review the output to identify changes (e.g., modified `instance_type`, `tags`, or `security_groups`).

3. **Resolve drift**  
   - **Option A: Update infrastructure to match Terraform configuration**  
     Apply the configuration to revert changes to the desired state.

     **Command**:
     ```bash
     terraform apply
     ```

   - **Option B: Update Terraform configuration to match infrastructure**  
     Modify `main.tf` to align with the current infrastructure state (e.g., update `instance_type` or `tags`). Then, re-run:

     **Command**:
     ```bash
     terraform plan
     ```

     Ensure no changes are proposed, confirming alignment.

4. **Automate with a Cron Job**  
   Schedule `terraform refresh` and `terraform plan` to run periodically to detect drift.

   **Example Cron Job** (runs daily at 2 AM):
   ```bash
   0 2 * * * /bin/bash -c "cd /path/to/terraform/project && terraform refresh && terraform plan > drift_report.txt"
   ```

   - Replace `/path/to/terraform/project` with your project directory.
   - The output (`drift_report.txt`) can be reviewed or sent to a monitoring system (e.g., via email or Slack).
   - To automate applying fixes, add `terraform apply -auto-approve` to the script (use with caution).

### Notes
- `terraform refresh` updates the state file but does not modify infrastructure.
- Automating `terraform apply` can overwrite manual changes, so review drift reports carefully.
- Use version control for `main.tf` to track configuration changes.

## Method 2: Using AWS CloudTrail Audit Logs

### Steps
1. **Enable CloudTrail in AWS**  
   Ensure CloudTrail is configured to log API calls for EC2 actions (e.g., `RunInstances`, `ModifyInstanceAttribute`).

   **AWS CLI Command** (to verify CloudTrail is enabled):
   ```bash
   aws cloudtrail describe-trails
   ```

   - If not enabled, create a trail in the AWS Console or via CLI:
     ```bash
     aws cloudtrail create-trail --name my-trail --s3-bucket-name my-bucket
     aws cloudtrail start-logging --name my-trail
     ```

2. **Query CloudTrail logs for EC2 changes**  
   Use AWS CloudTrail Lake or Athena to query logs for modifications to the EC2 instance.

   **Example Athena Query** (to find changes to an EC2 instance):
   ```sql
   SELECT eventTime, eventName, userIdentity.arn, requestParameters
   FROM cloudtrail_logs
   WHERE eventSource = 'ec2.amazonaws.com'
     AND requestParameters LIKE '%i-0b43eaedb3705741f%'
     AND eventTime > '2025-08-01T00:00:00Z';
   ```

   - Replace `i-0b43eaedb3705741f` with your EC2 instance ID.
   - This query identifies actions like `ModifyInstanceAttribute` or `AssociateIamInstanceProfile`.

3. **Analyze drift**  
   Review the logs to identify changes (e.g., updated `instance_type`, added `tags`, or modified `security_groups`).

4. **Resolve drift**  
   - **Option A: Revert changes in AWS**  
     Use the AWS Console or CLI to undo manual changes (e.g., revert `instance_type`).

     **Example CLI Command** (to revert instance type):
     ```bash
     aws ec2 modify-instance-attribute --instance-id i-0b43eaedb3705741f --instance-type "{\"Value\": \"t3.micro\"}"
     ```

   - **Option B: Update Terraform configuration**  
     Modify `main.tf` to match the current infrastructure state. Then, verify:

     **Command**:
     ```bash
     terraform plan
     ```

     Ensure no changes are proposed.

5. **Automate monitoring**  
   Set up a Lambda function or CloudWatch Events rule to trigger on specific EC2 API calls and notify your team (e.g., via SNS or Slack).

   **Example CloudWatch Events Rule** (to detect EC2 modifications):
   ```json
   {
     "source": ["aws.ec2"],
     "detail-type": ["AWS API Call via CloudTrail"],
     "detail": {
       "eventSource": ["ec2.amazonaws.com"],
       "eventName": ["ModifyInstanceAttribute", "RunInstances", "TerminateInstances"]
     }
   }
   ```

### Notes
- CloudTrail provides detailed audit trails but requires setup (S3 bucket, optional Athena integration).
- Combine with `terraform plan` to confirm drift and decide whether to update infrastructure or configuration.
- Regularly review logs to catch unauthorized or unexpected changes.

## General Notes
- Both methods can be used together for comprehensive drift management.
- Always back up your Terraform state file (`terraform.tfstate`) before running commands.
- Minimal required attributes for `aws_instance` in `main.tf`:
  - `ami`
  - `instance_type`
  - `subnet_id` or `availability_zone`
  - `vpc_security_group_ids`
  - `key_name` (if SSH access is needed)
  - `tags` (optional but recommended)
- After resolving drift, run `terraform apply` to ensure the infrastructure matches the configuration.