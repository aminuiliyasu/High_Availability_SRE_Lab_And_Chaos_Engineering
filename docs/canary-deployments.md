# Canary Deployments Documentation

## Overview

Canary deployments are a progressive delivery strategy that allows you to safely roll out new versions of your application by gradually shifting traffic from the old version to the new version.

## How It Works

### Traditional Deployment vs Canary Deployment

**Traditional Deployment**:
- Deploy new version
- Switch all traffic at once
- High risk if new version has issues

**Canary Deployment**:
- Deploy new version alongside old version
- Gradually shift traffic (10% → 25% → 50% → 100%)
- Monitor metrics continuously
- Rollback if issues detected

## Implementation with Istio

### Step 1: Deploy New Version

Deploy the new version (v2) alongside the existing version (v1):

```bash
kubectl apply -f kubernetes/canary/canary-deployment.yaml
```

### Step 2: Configure Traffic Splitting

Use Istio VirtualService to split traffic:

```yaml
apiVersion: networking.istio.io/v1beta1
kind: VirtualService
metadata:
  name: backend-canary
spec:
  hosts:
  - backend
  http:
  - route:
    - destination:
        host: backend
        subset: v1
      weight: 90
    - destination:
        host: backend
        subset: v2
      weight: 10
```

### Step 3: Monitor Metrics

Monitor key metrics during canary:
- Error rate
- Latency (P50, P95, P99)
- Request rate
- Availability

### Step 4: Gradually Increase Traffic

If metrics are healthy, increase traffic to v2:
- Phase 1: 10% → 25%
- Phase 2: 25% → 50%
- Phase 3: 50% → 100%

### Step 5: Complete or Rollback

- **Complete**: If all metrics are healthy, route 100% traffic to v2
- **Rollback**: If metrics degrade, route 100% traffic back to v1

## Traffic Splitting Phases

### Phase 1: Initial Canary (10%)

```yaml
route:
  - destination:
      host: backend
      subset: v1
    weight: 90
  - destination:
      host: backend
      subset: v2
    weight: 10
```

**Duration**: 5-10 minutes
**Monitor**: Error rate, latency, availability

### Phase 2: Expand Canary (25%)

```yaml
route:
  - destination:
      host: backend
      subset: v1
    weight: 75
  - destination:
      host: backend
      subset: v2
    weight: 25
```

**Duration**: 10-15 minutes
**Monitor**: Continue monitoring all metrics

### Phase 3: Majority Traffic (50%)

```yaml
route:
  - destination:
      host: backend
      subset: v1
    weight: 50
  - destination:
      host: backend
      subset: v2
    weight: 50
```

**Duration**: 15-20 minutes
**Monitor**: Critical metrics closely

### Phase 4: Full Rollout (100%)

```yaml
route:
  - destination:
      host: backend
      subset: v2
    weight: 100
```

**Duration**: Monitor for 30+ minutes
**Next Step**: Remove v1 deployment if stable

## Automated Rollback

### Rollback Conditions

Automated rollback triggers when:

1. **Error Rate > 1%**
   - Condition: Error rate exceeds threshold for 2 minutes
   - Action: Route 100% traffic back to v1

2. **Latency > 300ms**
   - Condition: P95 latency exceeds threshold for 3 minutes
   - Action: Route 100% traffic back to v1

3. **Availability < 99%**
   - Condition: Availability drops below threshold for 2 minutes
   - Action: Route 100% traffic back to v1

### Rollback Configuration

```yaml
rollback_conditions:
  - name: high_error_rate
    metric: error_rate_v2
    operator: ">"
    threshold: 0.01
    duration: "2m"
    action: rollback
```

## Monitoring During Canary

### Key Metrics

#### Error Rate Comparison

```promql
# v1 Error Rate
sum(rate(istio_requests_total{
  destination_service_name="backend",
  destination_version="v1",
  response_code=~"5.."
}[5m])) / sum(rate(istio_requests_total{
  destination_service_name="backend",
  destination_version="v1"
}[5m]))

# v2 Error Rate
sum(rate(istio_requests_total{
  destination_service_name="backend",
  destination_version="v2",
  response_code=~"5.."
}[5m])) / sum(rate(istio_requests_total{
  destination_service_name="backend",
  destination_version="v2"
}[5m]))
```

#### Latency Comparison

```promql
# v1 P95 Latency
histogram_quantile(0.95,
  sum(rate(istio_request_duration_milliseconds_bucket{
    destination_service_name="backend",
    destination_version="v1"
  }[5m])) by (le)
)

# v2 P95 Latency
histogram_quantile(0.95,
  sum(rate(istio_request_duration_milliseconds_bucket{
    destination_service_name="backend",
    destination_version="v2"
  }[5m])) by (le)
)
```

### Grafana Dashboard

Use the Canary Deployment dashboard to monitor:
- Traffic split (v1 vs v2)
- Error rate comparison
- Latency comparison
- Request rate per version

## Best Practices

### 1. Start Small

- Begin with 10% traffic
- Monitor for sufficient time
- Gradually increase

### 2. Monitor Continuously

- Set up alerts before deployment
- Monitor metrics in real-time
- Compare v1 vs v2 metrics

### 3. Define Success Criteria

Before deployment, define:
- Acceptable error rate
- Latency thresholds
- Availability targets
- Rollback conditions

### 4. Have a Rollback Plan

- Automate rollback triggers
- Test rollback procedure
- Document rollback steps

### 5. Communicate

- Notify team before deployment
- Share deployment schedule
- Update on progress
- Document results

## Advanced Features

### Header-Based Routing

Route specific users to canary:

```yaml
http:
  - match:
    - headers:
        canary:
          exact: "true"
    route:
    - destination:
        host: backend
        subset: v2
      weight: 100
  - route:
    - destination:
        host: backend
        subset: v1
      weight: 100
```

### Percentage-Based Routing

Gradually shift traffic based on percentage:

```yaml
route:
  - destination:
      host: backend
      subset: v1
    weight: 90
  - destination:
      host: backend
      subset: v2
    weight: 10
```

### Time-Based Routing

Route traffic based on time:

```yaml
http:
  - match:
    - headers:
        time:
          regex: ".*"
    route:
    - destination:
        host: backend
        subset: v2
      weight: 100
```

## Troubleshooting

### Canary Not Receiving Traffic

1. Check VirtualService configuration
2. Verify DestinationRule subsets
3. Check pod labels match subsets
4. Verify Istio proxy status

### High Error Rate in Canary

1. Check application logs
2. Verify configuration
3. Check dependencies
4. Consider rollback

### Metrics Not Available

1. Verify Prometheus scraping
2. Check Istio metrics export
3. Verify service labels
4. Check Grafana data source

## Example Workflow

### Complete Canary Deployment

```bash
# 1. Deploy v2
kubectl apply -f kubernetes/canary/canary-deployment.yaml

# 2. Start with 10% traffic
kubectl apply -f kubernetes/canary/virtualservice-10percent.yaml

# 3. Monitor for 10 minutes
# Check Grafana dashboard

# 4. Increase to 25%
kubectl apply -f kubernetes/canary/virtualservice-25percent.yaml

# 5. Monitor for 15 minutes

# 6. Increase to 50%
kubectl apply -f kubernetes/canary/virtualservice-50percent.yaml

# 7. Monitor for 20 minutes

# 8. Increase to 100%
kubectl apply -f kubernetes/canary/virtualservice-100percent.yaml

# 9. Monitor for 30+ minutes

# 10. Remove v1 if stable
kubectl delete deployment backend-v1
```

---

**Canary deployments enable safe, incremental rollouts with automated rollback capabilities.**
