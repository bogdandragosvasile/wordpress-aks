# Architecture Documentation

## Overview

This repository contains a production-ready WordPress deployment on Azure Kubernetes Service (AKS) with comprehensive DevOps practices, security hardening, and observability.

## System Architecture

### Infrastructure Components

```
┌─────────────────────────────────────────────────────────────┐
│                     Azure Cloud                              │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   AKS        │  │   MySQL      │  │   Storage    │      │
│  │   Cluster    │  │   Flexible   │  │   Account    │      │
│  │              │  │   Server     │  │              │      │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘      │
│         │                 │                 │               │
│         └─────────────────┼─────────────────┘              │
│                           │                                  │
│  ┌────────────────────────┴──────────────────────────┐     │
│  │              Virtual Network (VNet)                │     │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐        │     │
│  │  │ AKS      │  │ MySQL    │  │ AppGW    │        │     │
│  │  │ Subnet   │  │ Subnet   │  │ Subnet   │        │     │
│  │  └──────────┘  └──────────┘  └──────────┘        │     │
│  └───────────────────────────────────────────────────┘     │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Key Vault    │  │ Container    │  │ Log          │      │
│  │              │  │ Registry     │  │ Analytics    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

### Kubernetes Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    AKS Cluster                              │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              Ingress Controller (NGINX)              │   │
│  └──────────────────────┬───────────────────────────────┘   │
│                         │                                    │
│  ┌──────────────────────┴───────────────────────────────┐   │
│  │              WordPress Namespace                       │   │
│  │                                                         │   │
│  │  ┌──────────────┐  ┌──────────────┐                  │   │
│  │  │ WordPress    │  │ WordPress    │  (3+ replicas)   │   │
│  │  │ Pod          │  │ Pod          │                  │   │
│  │  └──────┬───────┘  └──────┬───────┘                  │   │
│  │         │                 │                            │   │
│  │         └────────┬────────┘                            │   │
│  │                  │                                      │   │
│  │         ┌────────▼────────┐                            │   │
│  │         │  Service        │                            │   │
│  │         └─────────────────┘                            │   │
│  │                                                         │   │
│  │  ┌─────────────────────────────────────┐              │   │
│  │  │  Persistent Volume Claim (Azure File)│              │   │
│  │  └─────────────────────────────────────┘              │   │
│  │                                                         │   │
│  │  ┌─────────────────────────────────────┐              │   │
│  │  │  Secrets Store CSI (Key Vault)       │              │   │
│  │  └─────────────────────────────────────┘              │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              Monitoring Namespace                      │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐            │   │
│  │  │Prometheus│  │ Grafana  │  │Fluent Bit│            │   │
│  │  └──────────┘  └──────────┘  └──────────┘            │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. Azure Kubernetes Service (AKS)

- **Version**: Kubernetes 1.28+
- **Node Pools**:
  - System pool: 3-10 nodes (Standard_D2s_v3)
  - WordPress pool: 2-10 nodes (Standard_D4s_v3)
- **Features**:
  - Azure RBAC enabled
  - Network Policy (Azure CNI)
  - Key Vault Secrets Provider
  - Azure Monitor integration
  - Auto-scaling enabled

### 2. Azure Database for MySQL Flexible Server

- **Version**: MySQL 8.0
- **SKU**: GP_Gen5_2 (configurable)
- **High Availability**: Zone-redundant
- **Backup**: 7-day retention, geo-redundant
- **Network**: Private endpoint in dedicated subnet

### 3. Azure Storage Account

- **Type**: Standard ZRS
- **Purpose**: WordPress uploads and media files
- **Access**: Via Azure File CSI driver
- **Backup**: Versioning enabled, 30-day retention

### 4. Azure Key Vault

- **Purpose**: Centralized secrets management
- **Integration**: Secrets Store CSI Driver
- **Secrets Stored**:
  - MySQL credentials
  - Storage account keys
  - Application secrets

### 5. Azure Container Registry (ACR)

- **SKU**: Premium
- **Features**: Geo-replication, image retention
- **Integration**: AKS pulls images directly

### 6. Monitoring Stack

- **Azure Monitor**: Log Analytics workspace
- **Prometheus**: Metrics collection
- **Grafana**: Visualization and dashboards
- **Fluent Bit**: Log shipping to Azure Monitor
- **OpenTelemetry**: Distributed tracing

## Network Architecture

### Subnets

1. **AKS Subnet** (10.0.1.0/24)
   - Hosts AKS node pools
   - Delegated to Microsoft.ContainerService/managedClusters

2. **MySQL Subnet** (10.0.2.0/24)
   - Hosts MySQL Flexible Server private endpoint
   - Delegated to Microsoft.DBforMySQL/flexibleServers

3. **Application Gateway Subnet** (10.0.3.0/24)
   - Reserved for Application Gateway (optional)

### Network Security

- Network Security Groups (NSG) on subnets
- Kubernetes Network Policies for pod-to-pod communication
- Private endpoints for MySQL and Key Vault
- TLS/SSL termination at ingress

## Security Architecture

### Defense in Depth

1. **Network Layer**
   - NSGs restricting traffic
   - Network Policies in Kubernetes
   - Private endpoints for sensitive services

2. **Identity & Access**
   - Azure RBAC for AKS
   - Kubernetes RBAC for cluster resources
   - Managed identities for service-to-service auth

3. **Secrets Management**
   - Azure Key Vault for secrets
   - Secrets Store CSI Driver for pod access
   - No secrets in code or config files

4. **Container Security**
   - Non-root containers
   - Read-only root filesystem (where possible)
   - Dropped capabilities
   - Pod Security Standards (restricted)

5. **Image Security**
   - Vulnerability scanning (Trivy, Snyk)
   - Signed images
   - Minimal base images

## High Availability

### Application Level

- **Replicas**: Minimum 3 WordPress pods
- **Pod Disruption Budget**: Ensures availability during updates
- **Horizontal Pod Autoscaler**: Scales based on CPU/memory
- **Anti-affinity**: Pods spread across nodes

### Infrastructure Level

- **MySQL**: Zone-redundant high availability
- **Storage**: ZRS (Zone Redundant Storage)
- **ACR**: Geo-replication
- **AKS**: Multiple availability zones

## Scalability

### Horizontal Scaling

- **HPA**: Automatically scales pods based on metrics
- **Cluster Autoscaler**: Scales node pools based on demand
- **MySQL**: Can scale compute and storage independently

### Vertical Scaling

- Node pool VM sizes can be upgraded
- MySQL SKU can be upgraded
- Storage can be expanded

## Disaster Recovery

### Backup Strategy

- **Database**: Daily automated backups, 7-day retention
- **Storage**: Versioning enabled, 30-day retention
- **Configuration**: Version controlled in Git

### Recovery Procedures

- Database restore scripts available
- Infrastructure can be recreated via Terraform
- Application deployment via Helm charts

## Design Decisions

1. **Why AKS?**
   - Managed Kubernetes service reduces operational overhead
   - Native Azure integration
   - Enterprise-grade security and compliance

2. **Why MySQL Flexible Server?**
   - Managed service reduces DBA overhead
   - High availability built-in
   - Private endpoint support

3. **Why Helm?**
   - Standard Kubernetes package manager
   - Easy versioning and rollback
   - Template-based configuration

4. **Why Terraform?**
   - Infrastructure as Code
   - State management
   - Multi-cloud capability

5. **Why Azure Key Vault?**
   - Centralized secrets management
   - Audit logging
   - Integration with Azure services

## Future Enhancements

- [ ] Multi-region deployment
- [ ] CDN integration (Azure Front Door)
- [ ] Redis cache layer
- [ ] WordPress object cache
- [ ] Advanced monitoring with Application Insights
- [ ] GitOps with Flux/ArgoCD
- [ ] Blue-green deployments
- [ ] Canary releases

