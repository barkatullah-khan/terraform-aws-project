# AWS Cloud Infrastructure with Terraform

This project provisions AWS infrastructure in the Sydney region (`ap-southeast-2`) using Terraform.

## Architecture and Resources

- Custom VPC with CIDR `10.40.0.0/16`
- Two public subnets across separate Availability Zones
- Internet Gateway and public route table
- Two Amazon Linux EC2 instances (`t3.micro`)
- Encrypted Amazon EFS shared across both Availability Zones
- Encrypted 1 GiB gp3 EBS data volume
- Private S3 bucket with versioning, encryption, and lifecycle management
- CloudFront distribution using Origin Access Control (OAC) and HTTPS
- IAM role and instance profile for Systems Manager and presigned S3 uploads
- AWS Backup vault and daily backup plan with 7-day retention in Sydney

## Training Design

The EC2 instances are placed in public subnets with public IP addresses to avoid the recurring cost of a NAT Gateway or multiple interface VPC endpoints.

Their security group has no inbound rules. Administration is performed through Systems Manager Session Manager.

This is a cost-conscious training design, not a recommended production architecture. Production environments should generally use private application subnets and appropriate VPC endpoints or NAT connectivity.

CloudFront serves the private S3 origin directly. The optional Lab 3 ALB origin is not included.

## Testing Results

| Test                                         | Result  |
| -------------------------------------------- | ------- |
| EC2 Systems Manager connectivity             | Passed  |
| EFS shared storage across both EC2 instances | Passed  |
| S3 object upload                             | Passed  |
| CloudFront HTTPS website access              | Passed  |
| AWS Backup recovery-point test               | Pending |

The CloudFront distribution successfully displayed:

`Lab 4 - S3 and CloudFront Working!`

## AWS Backup Note

The final configuration uses a Sydney backup vault with a daily backup plan and 7-day retention.

Cross-region backup to Singapore was attempted but blocked by an AWS Organizations Service Control Policy (SCP). Therefore, Singapore backup replication is not included in the final configuration.

## Prerequisites

- AWS CLI configured with appropriate permissions
- Terraform installed
- Access to an AWS account
- PowerShell or another terminal

## Terraform Commands

Run these commands from the project directory:

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

Review the plan before applying:

```powershell
terraform apply
```

Do not apply changes without reviewing the proposed infrastructure actions.

## EFS Exercise

Connect to both EC2 instances using Systems Manager Session Manager.

The user-data script installs EFS utilities, mounts the shared filesystem at `/mnt/shared`, and creates a hostname file.

Check `/mnt/shared` on both instances to verify that files are shared.

## S3 and CloudFront Exercise

Upload website content to the private S3 bucket. CloudFront provides HTTPS access through the configured origin access control.

## AWS Backup Exercise

The EFS filesystem and additional EBS volume are tagged with `Backup=daily`.

The backup plan runs daily and retains recovery points for seven days. An operational recovery-point test is still pending.

## Cleanup

After saving project evidence and confirming that the infrastructure is no longer needed, run:

```powershell
terraform destroy
```

Review the destroy plan carefully before approving it.

Empty the versioned S3 bucket and its object versions first if necessary. Terraform cannot automatically delete a non-empty versioned bucket.
