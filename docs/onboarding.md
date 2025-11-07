# Onboarding Guide

This guide will help you set up and deploy WordPress on Azure Kubernetes Service (AKS) from scratch.

## Prerequisites

### Required Tools

- **Azure CLI** (>= 2.50.0)
  ```bash
  curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
  az login
  ```

- **Terraform** (>= 1.5.0)
  ```bash
  wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
  unzip terraform_1.6.0_linux_amd64.zip
  sudo mv terraform /usr/local/bin/
  ```

- **kubectl** (>= 1.28)
  ```bash
  az aks install-cli
  ```

- **Helm** (>= 3.12.0)
  ```bash
  curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
  ```

- **Docker** (for building images)
  ```bash
  # Install Docker Desktop or Docker Engine
  ```

- **Git** (for cloning repository)

### Azure Requirements

- Active Azure subscription
- Contributor or Owner role on subscription
- Sufficient quotas for:
  - AKS clusters
  - VM cores
  - MySQL Flexible Server instances
  - Storage accounts

## Step 1: Clone Repository

```bash
git clone <repository-url>
cd wordpress
```

## Step 2: Configure Azure

### Login to Azure

```bash
az login
az account set --subscription "<subscription-id>"
```

### Create Service Principal (for CI/CD)

```bash
az ad sp create-for-rbac --name "wordpress-aks-sp" \
  --role contributor \
  --scopes /subscriptions/<subscription-id> \
  --sdk-auth
```

Save the output - you'll need it for CI/CD secrets.

## Step 3: Configure Terraform

### Set Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your values:

```hcl
resource_group_name     = "rg-wordpress-aks-prod"
location                = "East US"
environment             = "prod"

aks_cluster_name        = "aks-wordpress-prod"
mysql_server_name       = "mysql-wordpress-prod"
mysql_admin_login       = "wpadmin"
mysql_admin_password    = "CHANGE_ME_STRONG_PASSWORD"
key_vault_name          = "kv-wordpress-prod"
acr_name                = "acrwordpressprod"
```

### Configure Backend (Optional)

For production, configure Terraform backend:

```bash
# Create storage account for state
az storage account create \
  --name tfstate<unique-id> \
  --resource-group <rg-name> \
  --location eastus \
  --sku Standard_LRS

# Create container
az storage container create \
  --name tfstate \
  --account-name tfstate<unique-id>
```

Update `terraform/main.tf` backend configuration.

## Step 4: Deploy Infrastructure

### Initialize Terraform

```bash
cd terraform
terraform init
```

### Plan Deployment

```bash
terraform plan -out=tfplan
```

Review the plan carefully.

### Apply Infrastructure

```bash
terraform apply tfplan
```

This will take 15-30 minutes. Wait for completion.

### Save Outputs

```bash
terraform output -json > ../outputs.json
```

## Step 5: Configure kubectl

```bash
az aks get-credentials \
  --resource-group $(terraform output -raw resource_group_name) \
  --name $(terraform output -raw aks_cluster_name)
```

Verify connection:

```bash
kubectl get nodes
```

## Step 6: Install Prerequisites

### Install NGINX Ingress Controller

```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update

helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --set controller.service.annotations."service\.beta\.kubernetes\.io/azure-load-balancer-health-probe-request-path"=/healthz
```

### Install cert-manager

```bash
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.13.0/cert-manager.yaml
kubectl wait --for=condition=ready pod -l app.kubernetes.io/instance=cert-manager -n cert-manager --timeout=300s
```

### Create ClusterIssuer

```bash
cat <<EOF | kubectl apply -f -
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: letsencrypt-prod
spec:
  acme:
    server: https://acme-v02.api.letsencrypt.org/directory
    email: admin@example.com
    privateKeySecretRef:
      name: letsencrypt-prod
    solvers:
    - http01:
        ingress:
          class: nginx
EOF
```

### Install Secrets Store CSI Driver

```bash
helm repo add secrets-store-csi-driver https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts
helm install csi-secrets-store secrets-store-csi-driver/secrets-store-csi-driver \
  --namespace kube-system \
  --set syncSecret.enabled=true
```

## Step 7: Configure Key Vault Access

### Grant AKS Access to Key Vault

The Terraform deployment should have already configured this. Verify:

```bash
az keyvault show --name <key-vault-name> --query properties.accessPolicies
```

### Update Helm Values

Edit `helm/wordpress/values.yaml`:

```yaml
keyVault:
  enabled: true
  vaultName: "<your-key-vault-name>"
  tenantId: "<your-tenant-id>"
```

Get tenant ID:

```bash
az account show --query tenantId -o tsv
```

## Step 8: Deploy WordPress

### Update Helm Values

Edit `helm/wordpress/values.yaml`:

```yaml
ingress:
  enabled: true
  hosts:
    - host: wordpress.example.com
      paths:
        - path: /
          pathType: Prefix
  tls:
    - secretName: wordpress-tls
      hosts:
        - wordpress.example.com
```

### Deploy WordPress

```bash
cd helm/wordpress
helm install wordpress . \
  --namespace wordpress \
  --create-namespace \
  --wait \
  --timeout 10m
```

### Verify Deployment

```bash
kubectl get pods -n wordpress
kubectl get ingress -n wordpress
```

## Step 9: Configure DNS

Get the ingress IP:

```bash
kubectl get ingress -n wordpress -o jsonpath='{.items[0].status.loadBalancer.ingress[0].ip}'
```

Create DNS A record pointing your domain to this IP.

## Step 10: Install Monitoring (Optional)

### Deploy Prometheus

```bash
kubectl apply -f manifests/prometheus.yaml
```

### Deploy Grafana

```bash
kubectl apply -f manifests/grafana.yaml
```

### Deploy Log Shipper

```bash
# Create secret for Log Analytics
kubectl create secret generic fluent-bit-secrets \
  --from-literal=workspace-id=<log-analytics-workspace-id> \
  --from-literal=workspace-key=<log-analytics-workspace-key> \
  -n monitoring

kubectl apply -f manifests/log-shipper.yaml
```

## Step 11: Configure CI/CD

### GitHub Actions

1. Add secrets to GitHub repository:
   - `AZURE_CREDENTIALS`: Service principal JSON
   - `ACR_REGISTRY`: Container registry URL
   - `ACR_USERNAME`: ACR username
   - `ACR_PASSWORD`: ACR password
   - `AZURE_RG`: Resource group name
   - `AKS_CLUSTER`: AKS cluster name
   - `KEY_VAULT_NAME`: Key Vault name
   - `AZURE_TENANT_ID`: Azure tenant ID
   - `STAGING_DOMAIN`: Staging domain
   - `PRODUCTION_DOMAIN`: Production domain
   - `SNYK_TOKEN`: Snyk API token (optional)

2. Push code to trigger workflows

### Azure DevOps

1. Create service connections:
   - Azure Resource Manager
   - Azure Container Registry
   - Kubernetes (AKS)

2. Create variable groups with secrets

3. Run pipeline

## Step 12: Initial WordPress Setup

1. Access WordPress: `https://your-domain.com`
2. Complete WordPress installation wizard
3. Configure WordPress settings
4. Install required plugins
5. Configure themes

## Troubleshooting

### Pods Not Starting

```bash
kubectl describe pod <pod-name> -n wordpress
kubectl logs <pod-name> -n wordpress
```

### Database Connection Issues

```bash
# Test MySQL connectivity
kubectl run mysql-test --image=mysql:8.0 --rm -it --restart=Never -- \
  mysql -h <mysql-fqdn> -u <user> -p
```

### Ingress Not Working

```bash
kubectl describe ingress -n wordpress
kubectl logs -n ingress-nginx -l app.kubernetes.io/name=ingress-nginx
```

### Key Vault Secrets Not Loading

```bash
kubectl describe pod <pod-name> -n wordpress
kubectl logs <pod-name> -n wordpress -c secrets-store
```

## Next Steps

- Review [DevOps Pipeline](devops-pipeline.md) documentation
- Set up [Monitoring](monitoring.md)
- Review [Security](security.md) best practices
- Configure backups
- Set up alerts

## Support

For issues:
1. Check [troubleshooting](#troubleshooting) section
2. Review logs: `kubectl logs -n wordpress`
3. Check Azure Monitor for infrastructure issues
4. Open an issue on GitHub

