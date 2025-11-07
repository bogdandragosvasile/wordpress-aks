# DevOps Pipeline Documentation

This document describes the CI/CD pipeline workflows for WordPress deployment on AKS.

## Pipeline Overview

The CI/CD pipeline consists of two main workflows:

1. **CI Pipeline** (Continuous Integration)
   - Runs on every push and pull request
   - Validates code quality
   - Runs tests
   - Scans for security vulnerabilities
   - Builds container images

2. **CD Pipeline** (Continuous Deployment)
   - Runs on main branch pushes and version tags
   - Deploys to staging and production
   - Includes rollback capabilities

## CI Pipeline

### Workflow: `.github/workflows/ci.yml`

#### Jobs

1. **Lint**
   - Terraform format and validate
   - Helm chart linting
   - YAML linting
   - Shell script linting (ShellCheck)

2. **Test**
   - PHPUnit tests
   - PHPStan static analysis
   - PHP CS Fixer code style checks

3. **Security Scan**
   - Trivy filesystem scan
   - Snyk dependency scan
   - Checkov IaC security scan

4. **Build**
   - Builds Docker image
   - Pushes to Azure Container Registry
   - Scans image for vulnerabilities
   - Tags images with branch/commit SHA

### Triggers

- Push to `main` or `develop` branches
- Pull requests to `main` or `develop`

## CD Pipeline

### Workflow: `.github/workflows/cd.yml`

#### Staging Deployment

**Trigger**: Push to `main` branch

**Steps**:
1. Azure login
2. Configure kubectl and Helm
3. Get AKS credentials
4. Create namespace
5. Install cert-manager (if not exists)
6. Install Secrets Store CSI Driver (if not exists)
7. Deploy WordPress with Helm
8. Run smoke tests
9. Send notification

#### Production Deployment

**Trigger**: 
- Version tags (`v*`)
- Manual workflow dispatch

**Steps**:
1. Azure login
2. Configure kubectl and Helm
3. Get AKS credentials
4. Create namespace
5. **Backup database** (critical step)
6. Deploy WordPress with Helm
7. Run smoke tests
8. Run integration tests
9. **Rollback on failure** (automatic)
10. Send notification

### Environment Protection

Production environment requires:
- Manual approval (if configured)
- Successful staging deployment
- Version tag or manual trigger

## Azure DevOps Pipeline

### Workflow: `azure-pipelines/main-pipeline.yml`

Similar structure to GitHub Actions with Azure DevOps-specific tasks.

### Stages

1. **Build**
   - Lint and validate
   - Run tests
   - Security scanning
   - Build and push images

2. **Deploy Staging**
   - Deploy to staging environment
   - Run smoke tests

3. **Deploy Production**
   - Backup database
   - Deploy to production
   - Run tests
   - Rollback on failure

## Required Secrets

### GitHub Secrets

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
- `SLACK_WEBHOOK`: Slack webhook URL (optional)

### Azure DevOps Variable Groups

Create variable group `wordpress-secrets` with:
- `ACR_NAME`: Container registry name
- `ACR_USERNAME`: ACR username
- `ACR_PASSWORD`: ACR password
- `AZURE_SUBSCRIPTION_ID`: Subscription ID
- `AZURE_TENANT_ID`: Tenant ID
- `AZURE_CLIENT_ID`: Service principal client ID
- `AZURE_CLIENT_SECRET`: Service principal secret

## Deployment Process

### Staging Deployment

1. Code pushed to `main` branch
2. CI pipeline runs and passes
3. CD pipeline triggers staging deployment
4. Helm upgrade/install executes
5. Smoke tests verify deployment
6. Notification sent

### Production Deployment

#### Option 1: Version Tag

```bash
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0
```

#### Option 2: Manual Trigger

1. Go to GitHub Actions
2. Select "CD" workflow
3. Click "Run workflow"
4. Select environment (staging/production)
5. Click "Run workflow"

### Rollback Process

#### Automatic Rollback

If deployment fails:
1. Helm rollback executed automatically
2. Database restore from backup
3. Notification sent

#### Manual Rollback

```bash
# Rollback Helm release
helm rollback wordpress --namespace wordpress

# Restore database
./scripts/restore.sh production <backup-file>
```

## Testing Strategy

### Unit Tests

- PHPUnit tests for PHP code
- Run in CI pipeline
- Must pass before deployment

### Integration Tests

- Test WordPress REST API
- Test database connectivity
- Test file uploads
- Run after production deployment

### Smoke Tests

- Test homepage accessibility
- Test admin panel
- Test health endpoint
- Test SSL certificate
- Run after every deployment

## Security Scanning

### Container Images

- **Trivy**: Scans for CVEs
- **Snyk**: Dependency vulnerabilities
- **Fail on**: CRITICAL and HIGH severity

### Infrastructure

- **Checkov**: Terraform security scanning
- **Terraform validate**: Configuration validation

### Code

- **PHPStan**: Static analysis
- **PHP CS Fixer**: Code style
- **ShellCheck**: Shell script linting

## Monitoring Pipeline

### Metrics

- Deployment success/failure rate
- Deployment duration
- Test execution time
- Image build time

### Alerts

- Failed deployments
- Security vulnerabilities found
- Test failures
- Long-running deployments

## Best Practices

1. **Never commit secrets**
   - Use Azure Key Vault
   - Use GitHub/Azure DevOps secrets

2. **Always test before production**
   - Staging deployment first
   - Smoke tests mandatory

3. **Backup before production**
   - Database backup required
   - Configuration backup recommended

4. **Use version tags**
   - Semantic versioning
   - Tag production releases

5. **Monitor deployments**
   - Watch pipeline execution
   - Monitor application after deployment

6. **Document changes**
   - Update CHANGELOG
   - Document breaking changes

## Troubleshooting

### Pipeline Failures

1. **Lint failures**
   - Fix formatting: `terraform fmt`
   - Fix Helm: `helm lint`

2. **Test failures**
   - Check test output
   - Run tests locally first

3. **Build failures**
   - Check Dockerfile
   - Verify base image availability

4. **Deployment failures**
   - Check kubectl access
   - Verify Helm chart values
   - Check pod logs

5. **Security scan failures**
   - Review vulnerabilities
   - Update dependencies
   - Use security patches

### Common Issues

**Issue**: Image pull errors
- **Solution**: Verify ACR credentials and permissions

**Issue**: Helm deployment timeout
- **Solution**: Increase timeout, check resource availability

**Issue**: Secrets not loading
- **Solution**: Verify Key Vault access, check CSI driver

## Advanced Configuration

### Custom Deployment Strategies

#### Blue-Green Deployment

Modify Helm values to use blue-green strategy:

```yaml
deployment:
  strategy:
    type: BlueGreen
```

#### Canary Deployment

Use Flagger or similar tool for canary deployments.

### GitOps

Consider using Flux or ArgoCD for GitOps:

```bash
# Install Flux
flux install

# Create GitRepository
flux create source git wordpress \
  --url=https://github.com/org/wordpress \
  --branch=main

# Create HelmRelease
flux create helmrelease wordpress \
  --source=GitRepository/wordpress \
  --chart=./helm/wordpress \
  --interval=5m
```

## References

- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Azure DevOps Pipelines](https://docs.microsoft.com/en-us/azure/devops/pipelines/)
- [Helm Documentation](https://helm.sh/docs/)
- [Terraform Documentation](https://www.terraform.io/docs)

