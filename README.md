# Secure AI Math Tutor - Full Stack Application

A production-ready, secure AI-powered math tutor application deployed on AWS EKS with comprehensive security scanning, monitoring, and CI/CD pipeline.

## Architecture

This application follows a secure, scalable architecture with:

- **Frontend**: Next.js 14 (TypeScript) with Tailwind CSS
- **Backend**: FastAPI with AI Agents SDK (Gemini 2.0)
- **Infrastructure**: AWS EKS, VPC, Route53, S3, WAF, Shield
- **Database**: MongoDB for data persistence
- **Cache**: Redis for session management
- **CI/CD**: GitHub Actions with Trivy, SonarQube, OWASP security scanning
- **Deployment**: ArgoCD for GitOps continuous deployment
- **Monitoring**: Prometheus & Grafana

## Infrastructure Components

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

## Project Structure

```
.
├── .github/
│   └── workflows/
│       └── security-scan.yml      # CI/CD pipeline with security scanning
├── terraform/                      # Infrastructure as Code
│   ├── main.tf                    # Provider configuration
│   ├── variables.tf               # Input variables
│   ├── outputs.tf                 # Output values
│   ├── vpc.tf                     # VPC, subnets, NAT, IGW
│   ├── eks.tf                     # EKS cluster configuration
│   ├── security.tf                # WAF, Shield, Security Groups
│   ├── alb.tf                     # Application Load Balancer
│   ├── route53.tf                 # DNS configuration
│   ├── s3.tf                      # S3 buckets
│   └── helm.tf                    # Helm releases (ArgoCD, Prometheus)
├── k8s/                           # Kubernetes manifests
│   ├── namespace.yaml
│   ├── secret.yaml
│   ├── frontend-deployment.yaml
│   ├── backend-deployment.yaml
│   ├── mongodb-deployment.yaml
│   ├── redis-deployment.yaml
│   ├── hpa.yaml                   # Horizontal Pod Autoscaling
│   ├── network-policy.yaml        # Network security policies
│   └── argocd-application.yaml    # ArgoCD app definition
├── frontend/                      # Next.js application
│   ├── src/
│   ├── Dockerfile
│   └── package.json
└── backend/                       # FastAPI application
    ├── main.py
    ├── requirements.txt
    └── Dockerfile
```

## Prerequisites

- AWS Account with appropriate permissions
- GitHub Account
- Domain name (optional, for Route53)
- The following tools installed:
  - [Terraform](https://terraform.io) >= 1.7.0
  - [kubectl](https://kubernetes.io/docs/tasks/tools/)
  - [AWS CLI](https://aws.amazon.com/cli/) v2
  - [Docker](https://docker.com)
  - [Node.js](https://nodejs.org) >= 20
  - [Python](https://python.org) >= 3.11

## Setup Instructions

### 1. Configure AWS Credentials

```bash
# Configure AWS CLI
aws configure

# Or export environment variables
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_REGION="us-east-1"
```

### 2. Set Up Secrets

#### GitHub Secrets

Configure the following secrets in your GitHub repository:

- `AWS_ROLE_ARN`: IAM role for GitHub Actions
- `AWS_REGION`: AWS region (e.g., us-east-1)
- `SONAR_TOKEN`: SonarQube authentication token
- `SONAR_HOST_URL`: SonarQube server URL
- `EKS_CLUSTER_NAME`: EKS cluster name
- `ARGOCD_SERVER`: ArgoCD server URL
- `ARGOCD_PASSWORD`: ArgoCD admin password

#### Application Secrets

Create a `.env` file in the backend directory:

```bash
cd backend
cp .env.example .env
# Edit .env and add your Gemini API key
```

Get your Gemini API key from [Google AI Studio](https://aistudio.google.com/app/apikey)

### 3. Deploy Infrastructure

```bash
cd terraform

# Copy and configure variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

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

## Local Development

### Frontend

```bash
cd frontend

# Install dependencies
npm install

# Set environment variables
cp .env.example .env.local
# Edit .env.local

# Run development server
npm run dev

# Open http://localhost:3000
```

### Backend

```bash
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Set environment variables
cp .env.example .env
# Edit .env and add your GEMINI_API_KEY

# Run development server
python main.py

# API docs available at http://localhost:8000/docs
```

### Docker Build

```bash
# Build frontend
docker build -t secure-app-frontend:latest ./frontend

# Build backend
docker build -t secure-app-backend:latest ./backend
```

## CI/CD Pipeline

The GitHub Actions workflow automatically:

1. **Security Scanning**:
   - SonarQube code quality analysis
   - OWASP dependency vulnerability checking
   - Trivy container image scanning
   - Trivy filesystem scanning

2. **Build**:
   - Builds Docker images for frontend and backend
   - Pushes images to GitHub Container Registry

3. **Infrastructure**:
   - Validates Terraform configuration
   - Plans infrastructure changes
   - Applies changes on main branch

4. **Deployment**:
   - Updates image tags in Kubernetes manifests
   - Syncs ArgoCD application
   - Waits for healthy deployment

## Security Features

- **WAF Protection**: AWS WAF with managed rule sets
- **DDoS Protection**: AWS Shield (optional Advanced)
- **Network Security**: Security groups, Network ACLs, Network Policies
- **Encryption**: KMS encryption for EKS secrets
- **HTTPS**: TLS termination at ALB with ACM certificates
- **Container Scanning**: Trivy for vulnerability detection
- **Code Analysis**: SonarQube for code quality
- **Dependency Checking**: OWASP for known vulnerabilities
- **Least Privilege**: IAM roles with minimal permissions
- **Secrets Management**: Kubernetes secrets, External Secrets Operator

## Troubleshooting

### Pods not starting

```bash
# Check pod status
kubectl describe pod <pod-name> -n secure-app

# Check logs
kubectl logs <pod-name> -n secure-app

# Check events
kubectl get events -n secure-app --sort-by='.lastTimestamp'
```

### ALB not accessible

```bash
# Check ALB status
kubectl get ingress -n secure-app

# Check target groups
aws elbv2 describe-target-health --target-group-arn <tg-arn>
```

### Database connection issues

```bash
# Test MongoDB connectivity
kubectl run -it --rm mongo-test --image=mongo:7.0 --restart=Never -- mongosh mongodb://mongodb:27017

# Test Redis connectivity
kubectl run -it --rm redis-test --image=redis:7-alpine --restart=Never -- redis-cli -h redis ping
```

## Cleanup

To destroy all resources:

```bash
# Delete Kubernetes resources
kubectl delete namespace secure-app
kubectl delete namespace argocd

# Destroy infrastructure
cd terraform
terraform destroy

# Clean up Docker images
docker system prune -a
```

## License

MIT

## Support

For issues and questions, please open a GitHub issue.
