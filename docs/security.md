# Security Documentation

This document outlines security practices and hardening measures for WordPress on AKS.

## Security Architecture

### Defense in Depth Layers

1. **Network Security**
2. **Identity & Access Management**
3. **Secrets Management**
4. **Container Security**
5. **Image Security**
6. **Runtime Security**
7. **Compliance & Auditing**

## Network Security

### Network Policies

Kubernetes Network Policies restrict pod-to-pod communication:

```bash
kubectl apply -f manifests/networkpolicy.yaml
```

**Policy Rules**:
- WordPress pods can only receive traffic from ingress controller
- WordPress pods can communicate with MySQL
- Egress allowed for DNS and HTTPS

### Network Security Groups (NSG)

Azure NSGs control traffic at subnet level:
- Allow HTTPS (443) and HTTP (80) inbound
- Deny all other inbound traffic
- Allow outbound to Azure services

### Private Endpoints

- MySQL: Private endpoint in dedicated subnet
- Key Vault: Private endpoint (optional)
- No public internet exposure

## Identity & Access Management

### Azure RBAC

AKS uses Azure RBAC for cluster access:
- Role assignments via Azure AD
- Integration with Azure AD groups
- Audit logging enabled

### Kubernetes RBAC

Minimal RBAC configuration:
- Service accounts with least privilege
- Role-based access per namespace
- Cluster roles only when necessary

### Managed Identities

- AKS cluster uses system-assigned managed identity
- No secrets stored for Azure service access
- Automatic credential rotation

## Secrets Management

### Azure Key Vault

All secrets stored in Key Vault:
- MySQL credentials
- Storage account keys
- Application secrets
- TLS certificates

### Secrets Store CSI Driver

Pods access secrets via CSI driver:
- No secrets in pod specs
- Automatic secret rotation
- Audit trail

### Secret Rotation

- Key Vault secrets rotated manually or via automation
- CSI driver syncs updated secrets
- Pods restart to pick up new secrets

## Container Security

### Pod Security Standards

Namespace enforces restricted policy:

```yaml
pod-security.kubernetes.io/enforce: restricted
pod-security.kubernetes.io/audit: restricted
pod-security.kubernetes.io/warn: restricted
```

### Security Context

WordPress pods run with:
- Non-root user (UID 33)
- Dropped capabilities (ALL)
- Read-only root filesystem (where possible)
- No privilege escalation

### Resource Limits

All containers have resource limits:
- CPU: 500m request, 1000m limit
- Memory: 256Mi request, 512Mi limit

## Image Security

### Base Images

- Official WordPress images
- Regularly updated
- Minimal attack surface

### Vulnerability Scanning

Images scanned in CI/CD:
- **Trivy**: CVE scanning
- **Snyk**: Dependency vulnerabilities
- **Fail on**: CRITICAL and HIGH severity

### Image Signing

Consider implementing:
- Notary v2 for image signing
- Policy enforcement for signed images

## Runtime Security

### Admission Controllers

AKS enables:
- Pod Security Standards
- Resource quotas
- Limit ranges

### Falco (Optional)

Runtime threat detection:

```bash
helm repo add falcosecurity https://falcosecurity.github.io/charts
helm install falco falcosecurity/falco
```

### Network Policies Enforcement

- Network policies enforced at cluster level
- Default deny all traffic
- Explicit allow rules required

## Compliance & Auditing

### Audit Logging

AKS audit logs sent to Log Analytics:
- API server access
- Authentication events
- Authorization decisions
- Resource modifications

### Compliance Standards

Designed to meet:
- **CIS Kubernetes Benchmark**
- **NIST Cybersecurity Framework**
- **Azure Security Benchmark**

### Security Scanning

Regular scans:
- Infrastructure: Checkov
- Containers: Trivy, Snyk
- Dependencies: Dependabot, Snyk

## Security Best Practices

### 1. Least Privilege

- Service accounts with minimal permissions
- RBAC roles scoped to namespace
- Azure roles scoped to resource group

### 2. Defense in Depth

- Multiple security layers
- No single point of failure
- Fail-secure defaults

### 3. Secure by Default

- Network policies deny by default
- Pod security standards enforced
- Secrets not in code

### 4. Regular Updates

- Kubernetes version updates
- Base image updates
- Dependency updates
- Security patches

### 5. Monitoring & Alerting

- Security event monitoring
- Anomaly detection
- Alert on suspicious activity

## Security Checklist

### Infrastructure

- [ ] Network policies enabled
- [ ] Private endpoints configured
- [ ] NSGs configured
- [ ] TLS/SSL enabled
- [ ] Firewall rules restrictive

### Access Control

- [ ] Azure RBAC configured
- [ ] Kubernetes RBAC configured
- [ ] Service accounts with least privilege
- [ ] Managed identities used

### Secrets

- [ ] Secrets in Key Vault
- [ ] No secrets in code
- [ ] CSI driver configured
- [ ] Secret rotation enabled

### Containers

- [ ] Non-root containers
- [ ] Security context configured
- [ ] Resource limits set
- [ ] Read-only filesystem (where possible)

### Monitoring

- [ ] Audit logging enabled
- [ ] Security events monitored
- [ ] Alerts configured
- [ ] Incident response plan

## Incident Response

### Detection

1. Monitor security events
2. Review audit logs
3. Check alerts

### Response

1. Isolate affected resources
2. Investigate root cause
3. Remediate vulnerabilities
4. Update security controls

### Recovery

1. Restore from backups
2. Verify integrity
3. Update documentation
4. Post-mortem review

## Security Tools

### Scanning Tools

- **Trivy**: Container scanning
- **Snyk**: Dependency scanning
- **Checkov**: IaC scanning
- **kube-score**: Kubernetes best practices

### Monitoring Tools

- **Azure Security Center**: Cloud security posture
- **Azure Defender**: Threat protection
- **Falco**: Runtime threat detection

### Compliance Tools

- **Azure Policy**: Policy enforcement
- **OPA Gatekeeper**: Policy as code

## Security Updates

### Process

1. Monitor security advisories
2. Assess impact
3. Plan update
4. Test in staging
5. Deploy to production
6. Verify and monitor

### Patching Schedule

- **Critical**: Immediate
- **High**: Within 7 days
- **Medium**: Within 30 days
- **Low**: Next maintenance window

## References

- [CIS Kubernetes Benchmark](https://www.cisecurity.org/benchmark/kubernetes)
- [Azure Security Benchmark](https://docs.microsoft.com/en-us/azure/security/benchmarks/)
- [Kubernetes Security Best Practices](https://kubernetes.io/docs/concepts/security/)
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)

