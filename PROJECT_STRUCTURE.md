# Project Structure & Deployment Guide

## Complete Project Structure

```
secure-app/
├── .github/
│   └── workflows/
│       └── security-scan.yml           # CI/CD with Trivy, SonarQube, OWASP
│
├── terraform/                          # Infrastructure as Code
│   ├── main.tf                         # Provider & backend configuration
│   ├── variables.tf                    # Input variables
│   ├── outputs.tf                      # Output values
│   ├── vpc.tf                          # VPC, subnets, NAT, IGW, flow logs
│   ├── eks.tf                          # EKS cluster with managed node groups
│   ├── security.tf                     # WAF, Shield, Security Groups, NACLs
│   ├── alb.tf                          # Application Load Balancer
│   ├── route53.tf                      # DNS configuration
│   ├── s3.tf                           # S3 buckets for logs and assets
│   ├── helm.tf                         # ArgoCD, Prometheus, External Secrets
│   └── terraform.tfvars.example        # Example configuration
│
├── k8s/                                # Kubernetes Manifests
│   ├── namespace.yaml                  # secure-app namespace
│   ├── secret.yaml                     # Secrets for app, MongoDB, Redis
│   ├── frontend-deployment.yaml        # Next.js deployment & service
│   ├── backend-deployment.yaml         # FastAPI deployment & service
│   ├── mongodb-deployment.yaml         # MongoDB StatefulSet
│   ├── redis-deployment.yaml           # Redis StatefulSet
│   ├── hpa.yaml                        # Horizontal Pod Autoscaling
│   ├── network-policy.yaml             # Network security policies
│   └── argocd-application.yaml         # ArgoCD GitOps configuration
│
├── frontend/                           # Next.js Frontend
│   ├── src/
│   │   ├── app/
│   │   │   ├── layout.tsx              # Root layout
│   │   │   ├── page.tsx                # Main chat interface
│   │   │   ├── globals.css             # Global styles
│   │   │   └── api/
│   │   │       └── health/
│   │   │           └── route.ts        # Health check endpoint
│   ├── public/                         # Static assets
│   ├── Dockerfile                      # Multi-stage production build
│   ├── package.json                    # Dependencies
│   ├── tsconfig.json                   # TypeScript configuration
│   ├── next.config.js                  # Next.js configuration
│   ├── tailwind.config.js              # Tailwind CSS configuration
│   ├── postcss.config.js               # PostCSS configuration
│   └── .env.example                    # Environment variables template
│
├── backend/                            # FastAPI Backend
│   ├── main.py                         # FastAPI app with AI Agents SDK
│   ├── requirements.txt                # Python dependencies
│   ├── Dockerfile                      # Multi-stage production build
│   └── .env.example                    # Environment variables template
│
├── .gitignore                          # Git ignore rules
├── README.md                           # Main documentation
└── PROJECT_STRUCTURE.md                # This file

```

## Architecture Flow

### 1. CI/CD Pipeline (GitHub Actions)
```
Git Push → GitHub Actions
    ↓
    ├─ SonarQube (Code Quality)
    ├─ OWASP Dependency Check (Vulnerabilities)
    └─ Trivy (Container & Filesystem Scanning)
    ↓
Docker Build (Frontend & Backend)
    ↓
Push to GitHub Container Registry
    ↓
Terraform Apply (Infrastructure)
    ↓
ArgoCD Sync (Deployment)
```

### 2. Infrastructure Layer
```
Internet
    ↓
Route53 (DNS)
    ↓
AWS WAF (Security Filtering)
    ↓
AWS Shield (DDoS Protection)
    ↓
Internet Gateway
    ↓
Application Load Balancer (Public Subnet)
    ↓
NAT Gateway (Outbound Traffic)
    ↓
EKS Cluster (Private Subnet)
    ├─ Frontend Pods (Next.js)
    ├─ Backend Pods (FastAPI + AI Agents)
    ├─ MongoDB (StatefulSet)
    ├─ Redis Cache (StatefulSet)
    └─ ArgoCD (GitOps)
```

### 3. Application Flow
```
User Request
    ↓
Route53 → ALB (HTTPS)
    ↓
Frontend Service (NodePort 30080)
    ↓
Frontend Pod (Next.js on :3000)
    ↓
Backend Service (NodePort 30081)
    ↓
Backend Pod (FastAPI on :8000)
    ↓
AI Agents SDK
    ↓
Gemini 2.0 Flash API
    ↓
Response ← Backend ← Frontend ← User
```

### 4. Data Flow
```
Backend Pod
    ├─ MongoDB Service (:27017)
    │   └─ Persistent Data
    │
    └─ Redis Service (:6379)
        └─ Session Cache
```

## Key Features Implemented

### Security
- [x] AWS WAF with managed rule sets (Common, SQL Injection, Known Bad Inputs)
- [x] Rate limiting (2000 requests per IP)
- [x] Geo-blocking capability
- [x] AWS Shield (optional Advanced)
- [x] Security Groups with least privilege
- [x] Network ACLs for subnet-level security
- [x] Network Policies for pod-to-pod communication
- [x] KMS encryption for secrets
- [x] TLS termination at ALB
- [x] VPC Flow Logs
- [x] Container image scanning (Trivy)
- [x] Dependency vulnerability scanning (OWASP)
- [x] Code quality analysis (SonarQube)

### High Availability
- [x] Multi-AZ deployment (3 availability zones)
- [x] Auto-scaling for pods (HPA)
- [x] Auto-scaling for nodes (EKS managed node groups)
- [x] Multiple replicas (3 frontend, 3 backend)
- [x] Health checks for all services
- [x] Self-healing deployments

### Monitoring & Observability
- [x] Prometheus metrics collection
- [x] Grafana dashboards
- [x] VPC Flow Logs to CloudWatch
- [x] ALB access logs to S3
- [x] EKS control plane logs
- [x] Application health endpoints

### DevOps & GitOps
- [x] Infrastructure as Code (Terraform)
- [x] GitOps deployment (ArgoCD)
- [x] Automated CI/CD pipeline
- [x] Security scanning in pipeline
- [x] Automated rollbacks (ArgoCD)
- [x] Version control for everything

## Deployment Checklist

### Prerequisites
- [ ] AWS account with admin access
- [ ] GitHub repository created
- [ ] Domain name (optional)
- [ ] Gemini API key obtained
- [ ] Tools installed (Terraform, kubectl, AWS CLI, Docker)

### Infrastructure Setup
- [ ] Configure AWS credentials
- [ ] Update `terraform/terraform.tfvars.example` and save as `terraform.tfvars`
- [ ] Run `terraform init`
- [ ] Run `terraform plan` and review
- [ ] Run `terraform apply`
- [ ] Save outputs (EKS cluster name, ALB DNS, etc.)

### Application Setup
- [ ] Configure kubectl: `aws eks update-kubeconfig --name <cluster-name>`
- [ ] Update `k8s/secret.yaml` with actual secrets
- [ ] Update `k8s/*-deployment.yaml` with correct image URLs
- [ ] Apply Kubernetes manifests or configure ArgoCD
- [ ] Verify all pods are running

### GitHub Actions Setup
- [ ] Add repository secrets (AWS_ROLE_ARN, SONAR_TOKEN, etc.)
- [ ] Update `.github/workflows/security-scan.yml` with your values
- [ ] Push code to trigger first pipeline run
- [ ] Verify security scans pass

### Post-Deployment
- [ ] Update domain DNS to point to Route53 nameservers
- [ ] Verify HTTPS certificate is issued
- [ ] Test application end-to-end
- [ ] Configure Grafana dashboards
- [ ] Set up alerts (optional)

## Cost Estimation

### Monthly Costs (us-east-1)
| Service | Configuration | Estimated Cost |
|---------|--------------|----------------|
| EKS Cluster | 1 cluster | $73 |
| EKS Nodes | 3x t3.medium | $100 |
| NAT Gateway | 3 AZs | $100 |
| ALB | 1 load balancer | $23 |
| Route53 | 1 hosted zone | $0.50 |
| S3 | Logs storage (100GB) | $2 |
| CloudWatch | Logs & Metrics | $10 |
| KMS | 1 key | $1 |
| **Total** | | **~$310/month** |

### Cost Optimization Options
1. Use fewer AZs (2 instead of 3): Save ~$35/month
2. Use t3.small instances: Save ~$50/month
3. Reduce node count to 2: Save ~$35/month
4. Use VPC endpoints instead of NAT: Save ~$100/month

## Quick Commands

### Terraform
```bash
# Initialize
cd terraform && terraform init

# Plan changes
terraform plan -out=tfplan

# Apply changes
terraform apply tfplan

# Destroy everything
terraform destroy
```

### Kubernetes
```bash
# Get kubeconfig
aws eks update-kubeconfig --name secure-app-eks --region us-east-1

# Check pods
kubectl get pods -n secure-app

# View logs
kubectl logs -f deployment/backend -n secure-app
kubectl logs -f deployment/frontend -n secure-app

# Port forward to service
kubectl port-forward -n secure-app svc/frontend 3000:3000

# Scale deployment
kubectl scale deployment backend -n secure-app --replicas=5
```

### Docker
```bash
# Build images
docker build -t secure-app-frontend:latest ./frontend
docker build -t secure-app-backend:latest ./backend

# Run locally
docker run -p 3000:3000 secure-app-frontend:latest
docker run -p 8000:8000 secure-app-backend:latest
```

### ArgoCD
```bash
# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Port forward to UI
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Sync application
argocd app sync secure-app

# View application status
argocd app get secure-app
```

## Next Steps

1. **Secure Secrets**: Move secrets to AWS Secrets Manager or use External Secrets Operator
2. **Custom Domain**: Configure your domain in Route53 and update ALB listeners
3. **SSL Certificate**: Request ACM certificate and attach to ALB
4. **Monitoring Alerts**: Configure alerting rules in Prometheus/Grafana
5. **Backup Strategy**: Set up automated backups for MongoDB and Redis
6. **Cost Monitoring**: Set up AWS Cost Explorer and budgets
7. **Documentation**: Add API documentation and architecture diagrams
8. **Testing**: Add integration and load testing to CI/CD pipeline
