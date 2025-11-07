# WordPress on Azure Kubernetes Service (AKS)

Production-ready WordPress deployment on Azure Kubernetes Service with comprehensive DevOps practices, security hardening, and observability.

## 🏗️ Architecture Overview

This repository provides a complete infrastructure-as-code solution for deploying WordPress on AKS with:

- **Infrastructure**: Terraform-managed Azure resources (AKS, MySQL, Storage, Key Vault)
- **Application**: Helm chart for WordPress deployment
- **CI/CD**: GitHub Actions and Azure DevOps pipelines
- **Security**: RBAC, Network Policies, Pod Security Standards, Key Vault integration
- **Observability**: Azure Monitor, Prometheus, Grafana integration
- **Compliance**: Automated security scanning, SAST/DAST checks

## 📁 Repository Structure

```
.
├── terraform/              # Infrastructure as Code
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── aks-cluster.tf
│   ├── mysql.tf
│   ├── networking.tf
│   ├── storage.tf
│   ├── keyvault.tf
│   └── monitoring.tf
├── helm/                   # Helm charts
│   └── wordpress/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── .github/               # GitHub Actions workflows
│   └── workflows/
├── azure-pipelines/       # Azure DevOps pipelines
├── scripts/               # Utility scripts
├── docs/                  # Documentation
├── manifests/             # Kubernetes manifests
└── docker/                # Dockerfile for WordPress
```

## 🚀 Quick Start

### Prerequisites

- Azure CLI installed and configured
- Terraform >= 1.5.0
- kubectl >= 1.28
- Helm >= 3.12
- Docker
- GitHub CLI (for repository setup)

### Initial Setup

1. **Clone and initialize**:
   ```bash
   git clone <repository-url>
   cd wordpress
   ```

2. **Configure Terraform variables**:
   ```bash
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Deploy Infrastructure**:
   ```bash
   cd terraform
   terraform init
   terraform plan
   terraform apply
   ```

4. **Configure kubectl**:
   ```bash
   az aks get-credentials --resource-group <rg-name> --name <aks-name>
   ```

5. **Deploy WordPress**:
   ```bash
   helm install wordpress ./helm/wordpress -f helm/wordpress/values.yaml
   ```

See [docs/onboarding.md](docs/onboarding.md) for detailed setup instructions.

## 📚 Documentation

- [Architecture](docs/architecture.md) - System architecture and design decisions
- [Onboarding](docs/onboarding.md) - Getting started guide
- [DevOps Pipeline](docs/devops-pipeline.md) - CI/CD workflow documentation
- [Monitoring](docs/monitoring.md) - Observability setup and usage
- [Security](docs/security.md) - Security practices and hardening

## 🔒 Security

- Kubernetes RBAC with least privilege
- Network Policies for pod-to-pod communication
- Pod Security Standards (restricted)
- Azure Key Vault for secrets management
- Automated vulnerability scanning (Trivy/Snyk)
- SAST/DAST pipeline checks

## 📊 Monitoring

- Azure Monitor integration
- Prometheus metrics collection
- Grafana dashboards
- Centralized logging

## 🤝 Contributing

1. Create a feature branch
2. Make your changes
3. Ensure all tests pass
4. Submit a pull request

## 📝 License

See [LICENSE](LICENSE) file for details.

## 🆘 Support

For issues and questions:
- Check [documentation](docs/)
- Review [troubleshooting guide](docs/troubleshooting.md)
- Open an issue on GitHub

