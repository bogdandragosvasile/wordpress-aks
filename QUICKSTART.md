# Quick Start Guide

## Repository Structure

```
wordpress/
├── terraform/              # Infrastructure as Code
│   ├── main.tf            # Main Terraform configuration
│   ├── variables.tf       # Variable definitions
│   ├── outputs.tf         # Output values
│   ├── aks-cluster.tf     # AKS cluster configuration
│   ├── mysql.tf           # MySQL Flexible Server
│   ├── networking.tf       # VNet, subnets, NSGs
│   ├── storage.tf         # Storage account
│   ├── keyvault.tf        # Key Vault and ACR
│   ├── monitoring.tf      # Log Analytics, App Insights
│   └── terraform.tfvars.example  # Example variables
│
├── helm/                   # Helm charts
│   └── wordpress/
│       ├── Chart.yaml      # Chart metadata
│       ├── values.yaml     # Default values
│       └── templates/      # Kubernetes manifests
│           ├── deployment.yaml
│           ├── service.yaml
│           ├── ingress.yaml
│           ├── secrets.yaml
│           ├── networkpolicy.yaml
│           ├── hpa.yaml
│           ├── pdb.yaml
│           └── ...
│
├── .github/workflows/      # GitHub Actions
│   ├── ci.yml             # Continuous Integration
│   └── cd.yml             # Continuous Deployment
│
├── azure-pipelines/       # Azure DevOps
│   └── main-pipeline.yml  # Main pipeline
│
├── scripts/               # Utility scripts
│   ├── backup.sh         # Database backup
│   ├── restore.sh        # Database restore
│   ├── lint.sh           # Linting script
│   ├── run-tests.sh      # Test runner
│   ├── smoke-tests.sh    # Smoke tests
│   └── integration-tests.sh  # Integration tests
│
├── manifests/             # Kubernetes manifests
│   ├── prometheus.yaml    # Prometheus setup
│   ├── grafana.yaml      # Grafana setup
│   ├── log-shipper.yaml  # Fluent Bit
│   ├── opentelemetry.yaml # OpenTelemetry
│   ├── rbac.yaml         # RBAC configuration
│   └── networkpolicy.yaml # Network policies
│
├── docker/                # Docker files
│   ├── Dockerfile        # WordPress Dockerfile
│   └── wp-config-docker.php  # WordPress config
│
├── docs/                  # Documentation
│   ├── architecture.md   # System architecture
│   ├── onboarding.md     # Setup guide
│   ├── devops-pipeline.md # CI/CD documentation
│   ├── monitoring.md     # Monitoring guide
│   └── security.md       # Security practices
│
├── .gitignore            # Git ignore rules
├── README.md             # Main README
├── LICENSE               # MIT License
├── composer.json         # PHP dependencies
└── .yamllint.yml        # YAML linting config
```

## Getting Started

### 1. Prerequisites

Install required tools:
- Azure CLI
- Terraform >= 1.5.0
- kubectl >= 1.28
- Helm >= 3.12.0
- Docker

### 2. Configure Terraform

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 3. Deploy Infrastructure

```bash
terraform init
terraform plan
terraform apply
```

### 4. Configure kubectl

```bash
az aks get-credentials --resource-group <rg-name> --name <aks-name>
```

### 5. Install Prerequisites

```bash
# NGINX Ingress
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm install ingress-nginx ingress-nginx/ingress-nginx --namespace ingress-nginx --create-namespace

# cert-manager
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml

# Secrets Store CSI Driver
helm repo add secrets-store-csi-driver https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts
helm install csi-secrets-store secrets-store-csi-driver/secrets-store-csi-driver --namespace kube-system
```

### 6. Deploy WordPress

```bash
cd helm/wordpress
helm install wordpress . --namespace wordpress --create-namespace
```

### 7. Configure CI/CD

Add secrets to GitHub/Azure DevOps (see docs/devops-pipeline.md)

## Key Features

✅ **Infrastructure as Code** - Terraform for all Azure resources  
✅ **Helm Charts** - Production-ready WordPress deployment  
✅ **CI/CD Pipelines** - GitHub Actions and Azure DevOps  
✅ **Security** - RBAC, Network Policies, Key Vault integration  
✅ **Monitoring** - Prometheus, Grafana, Azure Monitor  
✅ **High Availability** - Multi-replica, auto-scaling  
✅ **Backup/Restore** - Automated database backups  
✅ **Documentation** - Comprehensive guides  

## Next Steps

1. Read [onboarding.md](docs/onboarding.md) for detailed setup
2. Review [architecture.md](docs/architecture.md) for system design
3. Configure [monitoring.md](docs/monitoring.md) for observability
4. Review [security.md](docs/security.md) for security practices
5. Set up CI/CD using [devops-pipeline.md](docs/devops-pipeline.md)

## Support

For issues or questions:
- Check documentation in `docs/` directory
- Review troubleshooting sections
- Open an issue on GitHub

