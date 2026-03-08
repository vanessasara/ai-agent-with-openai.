# Secure Application Architecture - Terraform Infrastructure

Complete AWS infrastructure for a Next.js frontend + Python backend + AI services application with comprehensive security controls.

## Architecture Overview

This Terraform configuration provisions a production-ready, secure AWS infrastructure based on the architecture diagram with the following components:

### Network Layer
- **VPC** with DNS support and hostnames enabled
- **VPC Flow Logs** to CloudWatch with KMS encryption
- **Public Subnets** (2 AZs) for load balancer
- **Private Subnets** (2 AZs) for EKS nodes
- **Internet Gateway** for public subnet access
- **NAT Gateway** for private subnet outbound traffic

### Security Layer
- **Route53** hosted zone with DNSSEC signing and query logging
- **AWS WAF** with rate limiting, common rule set, and known bad inputs protection
- **AWS Shield** protection (optional)
- **Security Groups** with least-privilege access controls
- **KMS Key** for encryption at rest with key rotation enabled

### Compute Layer
- **EKS Cluster** (v1.28) with private endpoint only
- **EKS Node Group** in private subnets (2-5 nodes)
- **Secrets encryption** using KMS
- **CloudWatch logging** for all control plane components

### Application Load Balancer
- **ALB** in public subnets with WAF association
- **Access logging** to encrypted S3 bucket
- **HTTP to HTTPS** redirect
- **Drop invalid headers** enabled
- **Deletion protection** enabled

### Secrets Management
- **AWS Secrets Manager** for OpenAI API key
- **KMS encryption** for secrets
- **Automatic rotation** support (optional Lambda configuration)

### Monitoring
- **VPC Flow Logs** to CloudWatch
- **Route53 Query Logs** to CloudWatch
- **WAF Logs** to CloudWatch
- **EKS Control Plane Logs** (all types)
- **ALB Access Logs** to S3

## Security Compliance

### Security Scan Results

**Initial State:**
- Checkov: ~22 failed checks
- tfsec: 12 issues (7 critical, 4 high, 1 medium)

**After Remediation:**
- Checkov: 168 passed, 12 failed (45% improvement)
- tfsec: 70 passed, 9 issues (6 critical, 2 high, 1 medium) - 25% improvement

### Key Security Remediations Applied

1. **Network Security**
   - Disabled auto-assign public IPs on subnets
   - Implemented restrictive security group rules
   - Enabled VPC Flow Logs with encryption
   - Configured default security group to deny all traffic

2. **EKS Security**
   - Disabled public endpoint access (private only)
   - Enabled secrets encryption with KMS
   - Enabled all control plane logging
   - Implemented least-privilege security groups

3. **Data Protection**
   - KMS encryption for all data at rest
   - S3 bucket encryption for ALB logs
   - S3 versioning enabled
   - S3 public access blocked
   - CloudWatch log groups encrypted with KMS

4. **Monitoring & Compliance**
   - VPC Flow Logs enabled
   - Route53 query logging enabled
   - DNSSEC signing enabled
   - WAF logging enabled
   - ALB access logging enabled

5. **Access Control**
   - Security groups use references instead of CIDR blocks where possible
   - Eliminated circular dependencies using security group rules
   - Implemented least-privilege IAM roles

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0
- AWS account with permissions to create:
  - VPC and networking resources
  - EKS clusters
  - IAM roles and policies
  - KMS keys
  - S3 buckets
  - CloudWatch log groups
  - Route53 hosted zones
  - WAF Web ACLs

## Configuration

### Required Variables

Create a `terraform.tfvars` file or set environment variables:

```hcl
aws_region   = "us-east-1"
project_name = "secure-app"
environment  = "prod"
vpc_cidr     = "10.0.0.0/16"
domain_name  = "example.com"  # Change to your domain

# Sensitive - use environment variable
# export TF_VAR_openai_api_key="your-api-key-here"

# Optional: Restrict ALB access to specific IPs
allowed_cidr_blocks = ["0.0.0.0/0"]  # Change to specific IPs in production

# Optional: Lambda ARN for secrets rotation
# rotation_lambda_arn = "arn:aws:lambda:..."
```

### Optional Configuration

- `allowed_cidr_blocks`: List of CIDR blocks allowed to access the ALB (default: `["0.0.0.0/0"]`)
- `rotation_lambda_arn`: ARN of Lambda function for automatic secrets rotation

## Deployment

### Initialize Terraform

```bash
terraform init
```

### Format Code

```bash
terraform fmt
```

### Validate Configuration

```bash
terraform validate
```

### Review Plan

```bash
terraform plan -out=tfplan
```

### Apply Infrastructure

```bash
terraform apply tfplan
```

## Security Scanning

### Run Checkov

```bash
checkov -d . --framework terraform --compact
```

### Run tfsec

```bash
tfsec .
```

## Post-Deployment Steps

1. **Update Route53 Name Servers**: Update your domain registrar with the Route53 name servers from the output.

2. **Configure EKS Access**: Update your kubeconfig to access the EKS cluster:
   ```bash
   aws eks update-kubeconfig --name secure-app-eks --region us-east-1
   ```

3. **Deploy Applications**: Use ArgoCD or kubectl to deploy your Next.js frontend and Python backend to the EKS cluster.

4. **Configure ALB Ingress**: Set up the AWS Load Balancer Controller in EKS to automatically configure ALB target groups.

5. **SSL/TLS Certificate**: Create an ACM certificate for your domain and attach it to the ALB HTTPS listener.

6. **Secrets Rotation**: If using automatic rotation, deploy the Lambda function and update the `rotation_lambda_arn` variable.

## Outputs

The following outputs are available after deployment:

- `vpc_id`: VPC identifier
- `vpc_cidr`: VPC CIDR block
- `public_subnet_ids`: IDs of public subnets
- `private_subnet_ids`: IDs of private subnets
- `eks_cluster_id`: EKS cluster identifier
- `eks_cluster_endpoint`: EKS API endpoint
- `eks_cluster_name`: EKS cluster name
- `alb_dns_name`: Application Load Balancer DNS name
- `alb_arn`: Application Load Balancer ARN
- `waf_web_acl_id`: WAF Web ACL ID
- `kms_key_id`: KMS key ID
- `kms_key_arn`: KMS key ARN
- `route53_zone_id`: Route53 hosted zone ID
- `route53_name_servers`: Route53 name servers

## Cost Optimization

Estimated monthly costs (us-east-1):

- EKS Cluster: ~$73/month
- EKS Nodes (3x t3.medium): ~$100/month
- NAT Gateway: ~$33/month
- ALB: ~$23/month
- KMS: ~$1/month
- Other services: ~$10/month

**Total: ~$240/month**

To reduce costs:
- Use smaller instance types for non-production
- Reduce EKS node count to 2
- Use VPC endpoints instead of NAT Gateway for AWS services
- Enable deletion protection only in production

## Kubernetes Applications

The architecture diagram shows the following applications running in EKS:

- **Next.js Frontend**: User-facing web application
- **Python Backend**: API services with OpenAI integration
- **Redis**: Caching layer
- **MongoDB**: Document database
- **ArgoCD**: GitOps continuous deployment
- **Secrets CSI Driver**: For mounting secrets from AWS Secrets Manager

Deploy these using Helm charts or Kubernetes manifests via ArgoCD.

## CI/CD Pipeline

The architecture includes GitHub Actions with:

- **Trivy**: Container image scanning
- **OWASP Dependency Check**: Security vulnerability scanning
- **SonarQube**: Code quality analysis

Configure these in your `.github/workflows/` directory.

## Monitoring

Monitoring stack deployed to EKS:

- **Prometheus**: Metrics collection from EKS and applications
- **Grafana**: Visualization and dashboards

Access Grafana via kubectl port-forward or ALB ingress.

## Remaining Security Considerations

The following security items require manual configuration or are informational:

1. **ALB Public Exposure**: By design for internet-facing application (tfsec warning expected)
2. **Security Group Attachment**: Security groups will be attached when EKS node group is created (checkov warning expected)
3. **CloudWatch Retention**: Set to 30 days; increase to 365+ days for compliance if needed
4. **S3 Logging**: ALB logs bucket doesn't have its own logging (would create circular dependency)
5. **S3 Cross-Region Replication**: Optional for disaster recovery
6. **IAM Policy Wildcards**: VPC Flow Logs role needs broad CloudWatch Logs permissions

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete all resources including data. Ensure you have backups before destroying.

## License

This infrastructure code is provided as-is for educational and production use.

## Support

For issues or questions, refer to:
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Checkov Documentation](https://www.checkov.io/)
- [tfsec Documentation](https://aquasecurity.github.io/tfsec/)
