# Observability Documentation

## Overview

This document describes the observability stack deployed in the High-Availability SRE Lab, including Prometheus, Grafana, and Loki.

## Components

### 1. Prometheus

**Purpose**: Metrics collection and storage.

**Features**:
- Scrapes metrics from all services
- Stores time-series data
- Provides query language (PromQL)
- Alerting capabilities

**Configuration**:
- Scrape interval: 15 seconds
- Retention: 30 days
- Targets:
  - Kubernetes API server
  - Kubernetes nodes
  - Kubernetes pods
  - Istio service mesh
  - Application services

**Access**:
```bash
kubectl port-forward -n observability svc/prometheus 9090:9090
```
Then open: http://localhost:9090

### 2. Grafana

**Purpose**: Visualization and dashboards.

**Features**:
- Pre-configured dashboards
- Custom dashboard creation
- Alerting and notifications
- Data source integration

**Data Sources**:
- Prometheus (metrics)
- Loki (logs)

**Access**:
```bash
kubectl port-forward -n observability svc/grafana 3000:3000
```
Then open: http://localhost:3000
- Username: `admin`
- Password: `admin` (change on first login)

### 3. Loki

**Purpose**: Log aggregation.

**Features**:
- Centralized log collection
- Log querying (LogQL)
- Integration with Grafana
- Efficient storage

**Configuration**:
- Retention: 7 days (configurable)
- Storage: Filesystem (can be configured for object storage)

**Access**:
- Via Grafana (Loki data source)
- Direct API: `http://loki:3100`

## Key Metrics

### Service-Level Metrics

#### Request Rate
```
sum(rate(istio_requests_total{destination_service_namespace="default"}[5m]))
```

#### Error Rate
```
sum(rate(istio_requests_total{
  destination_service_namespace="default",
  response_code=~"5.."
}[5m])) / sum(rate(istio_requests_total{destination_service_namespace="default"}[5m]))
```

#### Latency (P50, P95, P99)
```
histogram_quantile(0.95,
  sum(rate(istio_request_duration_milliseconds_bucket{
    destination_service_namespace="default"
  }[5m])) by (le)
)
```

#### Availability
```
(
  sum(rate(istio_requests_total{
    destination_service_namespace="default",
    response_code!~"5.."
  }[5m]))
  /
  sum(rate(istio_requests_total{
    destination_service_namespace="default"
  }[5m]))
) * 100
```

### Infrastructure Metrics

#### CPU Usage
```
sum(rate(container_cpu_usage_seconds_total[5m])) by (pod, namespace)
```

#### Memory Usage
```
sum(container_memory_usage_bytes) by (pod, namespace)
```

#### Network Traffic
```
sum(rate(container_network_receive_bytes_total[5m])) by (pod, namespace)
sum(rate(container_network_transmit_bytes_total[5m])) by (pod, namespace)
```

## Dashboards

### Service Overview Dashboard

**Purpose**: Overall health of all services.

**Panels**:
- Request rate per service
- Error rate per service
- Latency (P50, P95, P99) per service
- Availability percentage

### SLI/SLO Dashboard

**Purpose**: Monitor Service Level Objectives.

**Panels**:
- Availability SLI (target: 99.9%)
- Error rate (target: < 0.1%)
- P95 latency (target: < 200ms)
- Error budget remaining
- Burn rate

### Chaos Experiment Dashboard

**Purpose**: Monitor chaos engineering experiments.

**Panels**:
- Active experiments
- Impact on services
- Recovery time
- System health during chaos

### Canary Deployment Dashboard

**Purpose**: Monitor canary deployments.

**Panels**:
- Traffic split (v1 vs v2)
- Error rate comparison
- Latency comparison
- Request rate per version

## Logging

### Log Collection

**Promtail** collects logs from:
- Kubernetes pods
- Container logs
- Application logs

### Log Queries (LogQL)

#### Filter by Service
```
{app="backend"}
```

#### Filter by Log Level
```
{app="backend"} |= "error"
```

#### Count Errors
```
sum(count_over_time({app="backend"} |= "error" [5m]))
```

## Alerting

### Alert Rules

Alerts are defined in Prometheus and can be configured to:
- Send notifications via webhook
- Trigger automated actions
- Display in Grafana

### Key Alerts

1. **High Error Rate**: Error rate > 0.1%
2. **Availability Below Target**: Availability < 99.9%
3. **High Latency**: P95 latency > 200ms
4. **Error Budget Burn Rate**: High error budget consumption

## Best Practices

### Metrics

1. **Use Labels Wisely**: Don't create high-cardinality metrics
2. **Set Appropriate Scrape Intervals**: Balance detail vs. resource usage
3. **Define SLIs**: Measure what matters to users
4. **Monitor Error Budgets**: Track SLO compliance

### Logging

1. **Structured Logging**: Use JSON format
2. **Appropriate Log Levels**: Use error, warn, info, debug
3. **Include Context**: Add request IDs, user IDs, etc.
4. **Avoid Sensitive Data**: Don't log passwords, tokens, etc.

### Dashboards

1. **Keep It Simple**: Focus on key metrics
2. **Use Appropriate Time Ranges**: Show relevant data
3. **Add Context**: Include thresholds and targets
4. **Make It Actionable**: Show what needs attention

## Troubleshooting

### Prometheus Not Scraping

1. Check service discovery:
```bash
kubectl get pods -l app=prometheus -n observability
kubectl logs -n observability -l app=prometheus
```

2. Verify targets in Prometheus UI
3. Check network policies

### Grafana Not Showing Data

1. Verify data source connection
2. Check query syntax
3. Verify time range
4. Check Prometheus metrics availability

### Loki Not Collecting Logs

1. Check Promtail pods:
```bash
kubectl get pods -l app=promtail -n observability
kubectl logs -n observability -l app=promtail
```

2. Verify log paths
3. Check Loki service connectivity

---

**Comprehensive observability is key to maintaining high availability and reliability.**
