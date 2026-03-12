# Quick Start Guide

This guide will get you up and running in under 10 minutes.

## Option 1: Local Development (Fastest)

### Prerequisites
- Docker & Docker Compose
- Gemini API key from [Google AI Studio](https://aistudio.google.com/app/apikey)

### Steps

1. **Clone and setup**
```bash
# Navigate to project directory
cd secure-app

# Copy environment files
cp backend/.env.example backend/.env
```

2. **Add your Gemini API key**
```bash
# Edit backend/.env and add:
GEMINI_API_KEY=your_actual_api_key_here
```

3. **Start all services**
```bash
docker-compose up
```

4. **Access the application**
- Frontend: [http://localhost:3000](http://localhost:3000)
- Backend API: [http://localhost:8000/docs](http://localhost:8000/docs)
- MongoDB: `localhost:27017` (admin/admin123)
- Redis: `localhost:6379` (password: redis123)

That's it! Ask a math question in the UI.

## Option 2: Local Development (without Docker)

### Prerequisites
- Node.js >= 20
- Python >= 3.11
- MongoDB & Redis (installed locally or Docker)

### Backend Setup

```bash
cd backend

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Setup environment
cp .env.example .env
# Edit .env and add your GEMINI_API_KEY

# Run backend
python main.py
```

Backend will be running at [http://localhost:8000](http://localhost:8000)

### Frontend Setup

```bash
cd frontend

# Install dependencies
npm install

# Setup environment
cp .env.example .env.local
# Edit .env.local if needed (default points to localhost:8000)

# Run frontend
npm run dev
```

Frontend will be running at [http://localhost:3000](http://localhost:3000)

### Start MongoDB & Redis

```bash
# Using Docker
docker run -d -p 27017:27017 --name mongodb mongo:7.0
docker run -d -p 6379:6379 --name redis redis:7-alpine
```

## Option 3: Full AWS Deployment

### Prerequisites
- AWS Account with admin access
- AWS CLI configured
- Terraform >= 1.7.0
- kubectl installed
- Domain name (optional)

### Quick Deploy

```bash
# 1. Configure Terraform
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# 2. Deploy infrastructure
terraform init
terraform plan
terraform apply  # Type 'yes' when prompted

# 3. Configure kubectl
aws eks update-kubeconfig --name secure-app-eks --region us-east-1

# 4. Create secrets
cd ../k8s
# Edit secret.yaml with actual values
kubectl apply -f secret.yaml

# 5. Deploy applications
kubectl apply -f namespace.yaml
kubectl apply -f mongodb-deployment.yaml
kubectl apply -f redis-deployment.yaml
kubectl apply -f backend-deployment.yaml
kubectl apply -f frontend-deployment.yaml
kubectl apply -f hpa.yaml
kubectl apply -f network-policy.yaml

# 6. Check deployment
kubectl get pods -n secure-app

# 7. Get ALB URL
kubectl get svc -n secure-app
```

## Testing the Application

### Sample Questions

Try these math questions:

1. "What is 15 + 27?"
2. "Multiply 12 by 8"
3. "Calculate (45 + 23) × 2"
4. "What is 100 divided by 4?"

### API Testing

```bash
# Health check
curl http://localhost:8000/health

# Chat endpoint
curl -X POST http://localhost:8000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "What is 5 + 3?"}'
```

## Troubleshooting

### Backend won't start
- Check if GEMINI_API_KEY is set in .env
- Verify Python version: `python --version` (should be >= 3.11)
- Check if port 8000 is available

### Frontend won't start
- Verify Node.js version: `node --version` (should be >= 20)
- Delete node_modules and reinstall: `rm -rf node_modules && npm install`
- Check if port 3000 is available

### Docker Compose issues
- Make sure Docker is running
- Check logs: `docker-compose logs backend`
- Rebuild containers: `docker-compose up --build`

### Kubernetes deployment issues
- Check pod status: `kubectl describe pod <pod-name> -n secure-app`
- Check logs: `kubectl logs <pod-name> -n secure-app`
- Verify secrets are created: `kubectl get secrets -n secure-app`

## Next Steps

1. **Customize the UI**: Edit `frontend/src/app/page.tsx`
2. **Add more tools**: Update `backend/main.py` with additional function_tool decorators
3. **Change AI model**: Update GEMINI_MODEL in .env
4. **Add authentication**: Implement user authentication
5. **Deploy to production**: Follow the full AWS deployment guide in README.md

## Useful Commands

### Docker Compose
```bash
# Start services
docker-compose up

# Start in background
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f backend

# Rebuild containers
docker-compose up --build
```

### Development
```bash
# Frontend - watch mode
npm run dev

# Backend - auto reload
python main.py

# Format frontend code
npm run lint

# Type check
npm run type-check
```

## Getting Help

- Check the main [README.md](README.md) for detailed documentation
- Review [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) for architecture details
- Open an issue on GitHub for bugs or questions
