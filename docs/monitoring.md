# Monitoring Documentation

This document describes the monitoring and observability setup for WordPress on AKS.

## Overview

The monitoring stack includes:

- **Azure Monitor**: Cloud-native monitoring
- **Prometheus**: Metrics collection
- **Grafana**: Visualization and dashboards
- **Fluent Bit**: Log shipping
- **OpenTelemetry**: Distributed tracing

## Azure Monitor Integration

### Log Analytics Workspace

Created via Terraform, collects:
- AKS cluster logs
- Application logs
- Audit logs
- Performance metrics

### Application Insights

- Application performance monitoring
- Request tracking
- Exception tracking
- Custom metrics

### Accessing Logs

```bash
# Query logs via Azure CLI
az monitor log-analytics query \
  --workspace <workspace-id> \
  --analytics-query "ContainerLog | where ContainerName == 'wordpress'"
```

### Kusto Queries

Example queries:

```kusto
// WordPress errors
ContainerLog
| where ContainerName == "wordpress"
| where LogEntry contains "ERROR"
| project TimeGenerated, LogEntry

// Pod restarts
KubePodInventory
| where ContainerStatus == "Restarting"
| project TimeGenerated, PodName, ContainerStatus
```

## Prometheus

### Deployment

Prometheus is deployed in the `monitoring` namespace:

```bash
kubectl apply -f manifests/prometheus.yaml
```

### Access

Port-forward to access Prometheus UI:

```bash
kubectl port-forward -n monitoring svc/prometheus 9090:9090
```

Access at: http://localhost:9090

### Metrics Collected

- Kubernetes cluster metrics
- Node metrics
- Pod metrics
- WordPress application metrics (if instrumented)

### ServiceMonitor

WordPress can expose metrics via ServiceMonitor:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: wordpress
spec:
  selector:
    matchLabels:
      app: wordpress
  endpoints:
  - port: http
    path: /metrics
```

## Grafana

### Deployment

```bash
kubectl apply -f manifests/grafana.yaml
```

### Access

Port-forward or via ingress:

```bash
kubectl port-forward -n monitoring svc/grafana 3000:3000
```

Default credentials:
- Username: `admin`
- Password: Check secret: `kubectl get secret grafana-secrets -n monitoring -o jsonpath='{.data.admin-password}' | base64 -d`

### Dashboards

#### WordPress Dashboard

Import dashboard JSON or create custom dashboard with:

- Request rate
- Response time
- Error rate
- Pod CPU/Memory usage
- Database connection pool

#### Kubernetes Dashboard

- Cluster overview
- Node metrics
- Pod metrics
- Namespace resource usage

### Data Sources

Configured data sources:
- Prometheus (default)
- Azure Monitor (optional)

## Fluent Bit Log Shipping

### Deployment

```bash
# Create secret for Log Analytics
kubectl create secret generic fluent-bit-secrets \
  --from-literal=workspace-id=<workspace-id> \
  --from-literal=workspace-key=<workspace-key> \
  -n monitoring

kubectl apply -f manifests/log-shipper.yaml
```

### Configuration

Fluent Bit runs as DaemonSet, collecting logs from:
- All pods in cluster
- System logs
- Application logs

### Log Format

Logs are enriched with:
- Kubernetes metadata
- Pod labels
- Namespace information
- Cluster name

## OpenTelemetry

### Deployment

```bash
kubectl apply -f manifests/opentelemetry.yaml
```

### Instrumentation

WordPress can send traces to OpenTelemetry collector:

```yaml
env:
- name: OTEL_EXPORTER_OTLP_ENDPOINT
  value: "http://opentelemetry-collector.opentelemetry.svc.cluster.local:4317"
```

## Alerts

### Azure Monitor Alerts

Create alert rules for:

1. **Pod Restarts**
   ```kusto
   KubePodInventory
   | where ContainerStatus == "Restarting"
   | summarize count() by bin(TimeGenerated, 5m)
   ```

2. **High CPU Usage**
   ```kusto
   Perf
   | where CounterName == "% Processor Time"
   | where CounterValue > 80
   ```

3. **Database Connection Errors**
   ```kusto
   ContainerLog
   | where LogEntry contains "database connection failed"
   ```

### Prometheus Alerts

Create PrometheusRule:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: wordpress-alerts
spec:
  groups:
  - name: wordpress
    rules:
    - alert: HighErrorRate
      expr: rate(wordpress_http_requests_total{status=~"5.."}[5m]) > 0.05
      for: 5m
      annotations:
        summary: "High error rate detected"
```

## Metrics to Monitor

### Application Metrics

- Request rate (requests/second)
- Response time (p50, p95, p99)
- Error rate (4xx, 5xx)
- Active connections
- Database query time

### Infrastructure Metrics

- CPU usage per pod/node
- Memory usage per pod/node
- Disk I/O
- Network throughput
- Pod restarts

### Database Metrics

- Connection pool usage
- Query execution time
- Slow queries
- Replication lag (if applicable)

## Dashboards

### WordPress Application Dashboard

Key panels:
1. Request rate (line chart)
2. Response time percentiles (line chart)
3. Error rate (line chart)
4. Active users (gauge)
5. Top endpoints (table)

### Infrastructure Dashboard

Key panels:
1. Cluster CPU/Memory usage
2. Node status
3. Pod status
4. Storage usage
5. Network throughput

### Database Dashboard

Key panels:
1. Connection pool
2. Query performance
3. Slow queries
4. Replication status
5. Backup status

## Logging Best Practices

1. **Structured Logging**
   - Use JSON format
   - Include correlation IDs
   - Add context information

2. **Log Levels**
   - ERROR: Critical issues
   - WARN: Warnings
   - INFO: Important events
   - DEBUG: Debug information

3. **Log Retention**
   - Application logs: 30 days
   - Audit logs: 90 days
   - Access logs: 7 days

## Troubleshooting

### Prometheus Not Scraping

```bash
# Check Prometheus targets
kubectl port-forward -n monitoring svc/prometheus 9090:9090
# Navigate to http://localhost:9090/targets
```

### Grafana Not Loading Data

1. Check data source connection
2. Verify Prometheus service is accessible
3. Check network policies

### Logs Not Appearing

```bash
# Check Fluent Bit pods
kubectl get pods -n monitoring -l app=fluent-bit

# Check Fluent Bit logs
kubectl logs -n monitoring -l app=fluent-bit

# Verify Log Analytics workspace
az monitor log-analytics workspace show --workspace-name <name>
```

## Cost Optimization

1. **Log Retention**
   - Reduce retention period
   - Archive old logs to cold storage

2. **Metrics Sampling**
   - Reduce scrape interval
   - Limit metrics collected

3. **Resource Limits**
   - Set appropriate resource limits
   - Use autoscaling

## References

- [Azure Monitor Documentation](https://docs.microsoft.com/en-us/azure/azure-monitor/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [Fluent Bit Documentation](https://docs.fluentbit.io/)

