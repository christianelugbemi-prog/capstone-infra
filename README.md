# Capstone Infrastructure - Terraform

This repository contains the Infrastructure as Code (IaC) for the DevOps Capstone project using Terraform.

## Architecture

- **VPC**: Custom VPC with public subnet
- **EC2**: t3.small instance running K3s Kubernetes
- **Security Groups**: Configured for SSH, HTTP, HTTPS, K3s API, and NodePort services
- **ECR**: Container registry for Docker images (optional)
- **IAM**: Instance profile with ECR access

## Prerequisites

- AWS CLI configured with credentials
- Terraform >= 1.0
- SSH key pair

## Quick Start

### 1. Clone the repository
```bash
git clone https://github.com/YOUR_USERNAME/capstone-infra.git
cd capstone-infra
```

### 2. Update terraform.tfvars
Edit `terraform.tfvars` with your values:
```hcl
aws_region     = "us-east-1"
instance_type  = "t3.small"
environment    = "dev"
project_name   = "capstone"
ssh_key_name   = "capstone-key"
ssh_public_key = "your-ssh-public-key-here"
```

### 3. Initialize Terraform
```bash
terraform init
```

### 4. Plan the infrastructure
```bash
terraform plan -out=tfplan
```

### 5. Apply the infrastructure
```bash
terraform apply tfplan
```

### 6. Get outputs
```bash
terraform output
```

Save the EC2 public IP - you'll need it for:
- SSH access: `ssh ubuntu@<EC2_IP>`
- Website access: `http://<EC2_IP>:30080`
- GitHub Actions secrets

## Outputs

- `ec2_public_ip`: Public IP address of the K3s instance
- `ec2_instance_id`: EC2 instance ID
- `ecr_repository_url`: ECR repository URL for Docker images

## Verify K3s Installation

SSH into the instance:
```bash
ssh ubuntu@<EC2_IP>
```

Check K3s status:
```bash
sudo systemctl status k3s
kubectl get nodes
kubectl get pods -A
```

## Cleanup

To destroy all resources:
```bash
terraform destroy
```

## Troubleshooting

### K3s not starting
Check logs:
```bash
sudo journalctl -u k3s -f
cat /var/log/k3s-install.log
```

### Can't connect to EC2
- Verify security group allows your IP
- Check SSH key is correct
- Ensure instance is running

### Kubectl not working
```bash
export KUBECONFIG=/home/ubuntu/.kube/config
kubectl get nodes
```

## File Structure

```
capstone-infra/
├── main.tf              # Main configuration (if using modules)
├── provider.tf          # AWS provider configuration
├── vpc.tf              # VPC, subnets, security groups
├── ec2.tf              # EC2 instance with K3s
├── ecr.tf              # ECR repository
├── iam.tf              # IAM roles and policies
├── variables.tf        # Variable definitions
├── outputs.tf          # Output definitions
├── terraform.tfvars    # Variable values (gitignored)
├── k3s-init.sh        # K3s installation script
└── README.md          # This file
```

## Cost Estimation

- EC2 t3.small: ~$15/month
- EBS 30GB: ~$3/month
- Elastic IP: Free (when attached)
- Data transfer: Variable

**Total: ~$18-25/month**

## Security Notes

- Never commit `terraform.tfvars` with real credentials
- Use AWS Secrets Manager for production
- Restrict security group rules to your IP
- Rotate SSH keys regularly

## Next Steps

After infrastructure is provisioned:
1. Note the EC2 public IP
2. Add it to GitHub Actions secrets as `K3S_HOST`
3. Add your SSH private key as `SSH_PRIVATE_KEY`
4. Deploy the application from capstone-app repository
