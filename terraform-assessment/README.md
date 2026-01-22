# TechCorp AWS Infrastructure - Terraform Deployment

This repository contains Terraform configurations to deploy a highly available, secure web application infrastructure on AWS.

## Architecture Overview

The infrastructure includes:
- **VPC** with public and private subnets across 2 availability zones
- **Internet Gateway** and **NAT Gateways** for internet connectivity
- **Application Load Balancer** distributing traffic to web servers
- **Bastion Host** for secure administrative access
- **Web Servers** (2x) running Apache in private subnets
- **Database Server** running PostgreSQL in private subnet
- **Security Groups** implementing least-privilege access

## Prerequisites

Before you begin, ensure you have:

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured
   ```bash
   aws configure
   ```
3. **Terraform** installed (version >= 1.0)
   ```bash
   # macOS
   brew install terraform
   
   # Linux
   wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
   unzip terraform_1.6.0_linux_amd64.zip
   sudo mv terraform /usr/local/bin/
   ```
4. **Your public IP address** (get it from https://whatismyip.com)

## Project Structure

```
terraform-assessment/
├── main.tf                      # Main infrastructure definitions
├── variables.tf                 # Variable declarations
├── outputs.tf                   # Output definitions
├── terraform.tfvars.example     # Example variable values
├── user_data/
│   ├── web_server_setup.sh     # Web server initialization script
│   └── db_server_setup.sh      # Database server initialization script
├── evidence/                    # Screenshots and documentation
└── README.md                    # This file
```

## Deployment Instructions

### Step 1: Clone and Setup

```bash
# Create project directory
mkdir terraform-assessment
cd terraform-assessment

# Copy all provided files into this directory
```

### Step 2: Configure Variables

```bash
# Copy the example file
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
nano terraform.tfvars
```

Update the following in `terraform.tfvars`:
```hcl
my_ip = "YOUR.IP.ADDRESS.HERE/32"  # Replace with your actual IP
ssh_password = "YourSecurePassword123!"  # Change to a secure password
```

### Step 3: Initialize Terraform

```bash
# Initialize Terraform (downloads required providers)
terraform init
```

### Step 4: Review the Plan

```bash
# See what Terraform will create
terraform plan
```

Review the output to ensure everything looks correct. You should see approximately 30+ resources to be created.

### Step 5: Deploy Infrastructure

```bash
# Apply the configuration
terraform apply

# Type 'yes' when prompted to confirm
```

**Note:** Deployment takes approximately 5-10 minutes.

### Step 6: Verify Outputs

After successful deployment, Terraform will display important information:

```
Outputs:

alb_url = "http://techcorp-alb-1234567890.us-east-1.elb.amazonaws.com"
bastion_public_ip = "54.123.456.789"
database_private_ip = "10.0.3.123"
load_balancer_dns = "techcorp-alb-1234567890.us-east-1.elb.amazonaws.com"
vpc_id = "vpc-0abc123def456"
web_server_1_private_ip = "10.0.3.45"
web_server_2_private_ip = "10.0.4.67"
```

## Testing the Infrastructure

### 1. Test Web Application via Load Balancer

```bash
# Get the ALB URL from outputs
terraform output alb_url

# Visit the URL in your browser or use curl
curl http://<load-balancer-dns>
```

You should see a custom webpage displaying the instance ID and availability zone.

### 2. SSH Access to Bastion Host

```bash
# Get bastion IP
BASTION_IP=$(terraform output -raw bastion_public_ip)

# SSH to bastion
ssh techcorp@$BASTION_IP
# Password: TechCorp2024! (or your custom password)
```

### 3. Access Web Servers from Bastion

```bash
# From bastion host, SSH to web servers
ssh techcorp@10.0.3.xxx  # Web server 1 private IP
ssh techcorp@10.0.4.xxx  # Web server 2 private IP
```

### 4. Access Database Server

```bash
# From bastion, SSH to database server
ssh techcorp@10.0.3.xxx  # Database private IP

# Once on DB server, connect to PostgreSQL
sudo -u postgres psql

# Or connect as techcorp_user
psql -U techcorp_user -d techcorp_db -h localhost
# Password: TechCorp2024!

# Test database queries
\l                    # List databases
\c techcorp_db       # Connect to database
\dt                  # List tables
SELECT * FROM users; # Query sample data
```

## Screenshots for Evidence

Capture the following screenshots for your submission:

1. **Terraform Plan Output**
   ```bash
   terraform plan > plan_output.txt
   ```

2. **Terraform Apply Completion**
   - Screenshot showing "Apply complete!" message

3. **AWS Console Views**
   - VPC with all subnets
   - EC2 instances (all 4 running)
   - Load Balancer with target groups
   - Security groups

4. **Load Balancer Testing**
   - Browser showing ALB URL with web page
   - Multiple refreshes showing different instance IDs

5. **SSH Access**
   - Terminal showing successful SSH to bastion
   - SSH from bastion to web server
   - SSH from bastion to database server

6. **Database Connection**
   - Terminal showing PostgreSQL connection
   - Query results from sample table

## Troubleshooting

### Web servers not responding through ALB
- Wait 3-5 minutes for user_data scripts to complete
- Check target group health in AWS Console
- Verify security group rules

### Cannot SSH to bastion
- Verify your IP address in terraform.tfvars
- Check security group allows SSH from your IP
- Ensure Elastic IP is attached

### Cannot access private instances from bastion
- Verify bastion security group is allowed in web/db security groups
- Check NAT Gateway is running
- Verify route tables are correctly associated

### PostgreSQL not accessible
- SSH to DB server and check service status: `sudo systemctl status postgresql`
- Check logs: `sudo tail -f /var/log/db_setup.log`
- Verify security group allows port 5432 from web servers

## Clean Up / Destroy Infrastructure

To avoid AWS charges, destroy the infrastructure when done:

```bash
# Destroy all resources
terraform destroy

# Type 'yes' when prompted
```

**Warning:** This will permanently delete all resources created by Terraform.

## Cost Estimate

Running this infrastructure costs approximately:
- **t3.micro instances** (3x): ~$0.0104/hour each
- **t3.small instance** (1x): ~$0.0208/hour
- **NAT Gateways** (2x): ~$0.045/hour each
- **Application Load Balancer**: ~$0.0225/hour
- **Elastic IPs**: Free when attached

**Total:** ~$0.20/hour or ~$4.80/day

## Security Best Practices Implemented

- ✅ Private subnets for application and database tiers
- ✅ Bastion host as single entry point
- ✅ Security groups with least-privilege access
- ✅ NAT Gateways for private subnet internet access
- ✅ No direct internet access to application servers
- ✅ Database only accessible from application tier

## Additional Notes

- The SSH password authentication is enabled for the assessment requirements
- In production, use SSH keys instead of passwords
- Consider using AWS Secrets Manager for sensitive data
- Implement HTTPS with ACM certificates for production
- Add CloudWatch monitoring and alarms
- Implement backup strategies for databases

## Support

For issues or questions:
1. Check the troubleshooting section
2. Review Terraform documentation: https://www.terraform.io/docs
3. Review AWS documentation: https://docs.aws.amazon.com

## Author

Created for TechCorp Month 1 Assessment - Cloud Infrastructure Deployment