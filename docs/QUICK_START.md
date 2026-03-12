# Quick Start Guide

## Prerequisites

- AWS CLI configured with credentials
- Terraform >= 1.0 installed
- Domain name registered (for Route53)

## Deployment Steps

### 1. Configure Variables

Edit `terraform.tfvars`:

```hcl
aws_region   = "us-east-1"          # Your AWS region
project_name = "secure-app"          # Your project name
environment  = "prod"                # Environment
vpc_cidr     = "10.0.0.0/16"        # VPC CIDR block
domain_name  = "example.com"         # Your domain

# Optional: Restrict ALB access
allowed_cidr_blocks = ["0.0.0.0/0"]  # Change to specific IPs

# Set via environment variable (DO NOT commit)
# export TF_VAR_openai_api_key="your-key"
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Validate Configuration

```bash
terraform validate
terraform fmt
```

### 4. Review Plan

```bash
terraform plan -out=tfplan
```

**Expected output:** 67 resources to create

### 5. Deploy Infrastructure

```bash
terraform apply tfplan
```

**Deployment time:** ~15-20 minutes

### 6. Post-Deployment Configuration

#### a. Configure kubectl for EKS

```bash
aws eks update-kubeconfig \
  --name secure-app-eks \
  --region us-east-1
```

#### b. Verify EKS Access

```bash
kubectl get nodes
```

#### c. Get ALB DNS Name

```bash
terraform output alb_dns_name
```

#### d. Get Route53 Name Servers

```bash
terraform output route53_name_servers
```

Update your domain registrar with these name servers.

## Security Scans

### Run Checkov

```bash
checkov -d . --framework terraform --compact
```

### Run tfsec

```bash
tfsec .
```

## Test Different Configurations

### Test us-west-2 Deployment

```bash
terraform plan -var-file=test-config-1.tfvars
```

### Test Restricted Access

```bash
terraform plan -var-file=test-config-2.tfvars
```

## Common Commands

```bash
# Format code
terraform fmt

# Validate syntax
terraform validate

# Plan changes
terraform plan

# Apply changes
terraform apply

# Show outputs
terraform output

# Destroy infrastructure
terraform destroy
```

## Troubleshooting

### Issue: EKS cluster not accessible

**Solution:** Check security group rules and ensure you're using private endpoint

```bash
aws eks describe-cluster --name secure-app-eks --query 'cluster.resourcesVpcConfig'
```

### Issue: ALB not receiving traffic

**Solution:** Verify WAF rules and security group ingress

```bash
aws wafv2 list-web-acls --scope REGIONAL --region us-east-1
```

### Issue: Terraform state lock

**Solution:** If using remote state, clear lock

```bash
# Manually unlock (use with caution)
terraform force-unlock <LOCK_ID>
```

## Cost Optimization

### Reduce Costs (Development)

Edit `terraform.tfvars`:

```hcl
# Use smaller instances
# Change in main.tf line ~335:
# instance_types = ["t3.small"]  # Instead of t3.medium

# Reduce node count
# Change in main.tf line ~330:
# desired_size = 2  # Instead of 3
# min_size     = 1  # Instead of 2
```

**Savings:** ~$40/month

### Enable Deletion Protection (Production)

Already enabled by default in `main.tf`:

```hcl
enable_deletion_protection = true
```

## Next Steps

1. **Deploy Applications**
   - Install AWS Load Balancer Controller
   - Deploy Next.js frontend
   - Deploy Python backend
   - Deploy Redis and MongoDB
   - Deploy ArgoCD

2. **Configure SSL/TLS**
   - Request ACM certificate
   - Attach to ALB HTTPS listener

3. **Set Up CI/CD**
   - Configure GitHub Actions
   - Add Trivy, OWASP, SonarQube
   - Integrate with ArgoCD

4. **Configure Monitoring**
   - Deploy Prometheus
   - Deploy Grafana
   - Create dashboards

## Important Notes

- **Secrets:** Never commit `terraform.tfvars` with sensitive data
- **State:** Consider using remote state (S3 + DynamoDB)
- **Backups:** Enable automated backups for EKS data
- **Updates:** Keep Terraform and provider versions updated

## Support

For issues or questions:
- Review `README.md` for detailed documentation
- Check `TEST_REPORT.md` for validation results
- Refer to AWS documentation

## Quick Reference

| Resource | Count | Purpose |
|----------|-------|---------|
| VPC | 1 | Network isolation |
| Subnets | 4 | 2 public, 2 private |
| EKS | 1 | Kubernetes cluster |
| ALB | 1 | Load balancer |
| WAF | 1 | Web application firewall |
| KMS | 1 | Encryption key |
| Total | 67 | All resources |

**Estimated Cost:** $240/month (us-east-1)
