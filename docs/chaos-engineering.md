# Chaos Engineering Documentation

## Overview

Chaos Engineering is the practice of intentionally injecting failures into a system to validate its resilience and identify weaknesses before they cause outages.

## Chaos Mesh

Chaos Mesh is a cloud-native chaos engineering platform that orchestrates chaos experiments on Kubernetes.

## Installation

### Full Installation

```bash
# Install CRDs
curl -sSL https://mirrors.chaos-mesh.org/latest/crd.yaml | kubectl apply -f -

# Create namespace
kubectl create ns chaos-mesh

# Install via Helm
helm repo add chaos-mesh https://charts.chaos-mesh.org
helm install chaos-mesh chaos-mesh/chaos-mesh --namespace=chaos-mesh
```

### Verify Installation

```bash
kubectl get pods -n chaos-mesh
```

## Experiment Types

### 1. Pod Failure

**Purpose**: Test self-healing capabilities when pods are terminated.

**Example**:
```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: PodChaos
metadata:
  name: pod-failure-example
spec:
  action: pod-failure
  mode: one
  duration: "30s"
  selector:
    namespaces:
      - default
    labelSelectors:
      app: backend
```

**What to Observe**:
- Pod recreation time
- Service availability during failure
- Traffic routing to healthy pods
- Error rate impact

### 2. Network Latency

**Purpose**: Simulate network delays and test service behavior under slow network conditions.

**Example**:
```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: NetworkChaos
metadata:
  name: network-latency-example
spec:
  action: delay
  mode: one
  selector:
    labelSelectors:
      app: backend
  delay:
    latency: "100ms"
    jitter: "50ms"
  duration: "5m"
```

**What to Observe**:
- Request latency increase
- Timeout behavior
- Circuit breaker activation
- User experience impact

### 3. Network Partition

**Purpose**: Test service behavior when network connectivity is lost.

**Example**:
```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: NetworkChaos
metadata:
  name: network-partition-example
spec:
  action: partition
  mode: one
  selector:
    labelSelectors:
      app: backend
  direction: both
  duration: "2m"
```

**What to Observe**:
- Service isolation
- Failover mechanisms
- Data consistency
- Recovery time

### 4. CPU Stress

**Purpose**: Test service behavior under CPU pressure.

**Example**:
```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: StressChaos
metadata:
  name: cpu-stress-example
spec:
  mode: one
  selector:
    labelSelectors:
      app: backend
  stressors:
    cpu:
      workers: 2
      load: 80
  duration: "5m"
```

### 5. Memory Stress

**Purpose**: Test service behavior under memory pressure.

**Example**:
```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: StressChaos
metadata:
  name: memory-stress-example
spec:
  mode: one
  selector:
    labelSelectors:
      app: backend
  stressors:
    memory:
      workers: 2
      size: "256Mi"
  duration: "5m"
```

## Running Experiments

### Apply Experiment

```bash
kubectl apply -f kubernetes/chaos-mesh/experiments/pod-failure.yaml
```

### Check Experiment Status

```bash
kubectl get podchaos
kubectl get networkchaos
kubectl get stresschaos
```

### Describe Experiment

```bash
kubectl describe podchaos pod-failure-example
```

### Delete Experiment

```bash
kubectl delete podchaos pod-failure-example
```

## Monitoring During Chaos

### Key Metrics to Monitor

1. **Service Availability**
   - Request success rate
   - Error rate
   - Uptime percentage

2. **Latency**
   - P50, P95, P99 latency
   - Request duration
   - Timeout rate

3. **Resource Usage**
   - CPU utilization
   - Memory usage
   - Network traffic

4. **Recovery Time**
   - Time to detect failure
   - Time to recover
   - Time to stabilize

### Grafana Dashboards

Monitor experiments using:
- Service Overview dashboard
- Chaos Experiment dashboard
- SLI/SLO dashboard

## Best Practices

### 1. Start Small

- Begin with low-impact experiments
- Gradually increase severity
- Test in non-production first

### 2. Define Hypotheses

Before running experiments, define:
- What you expect to happen
- What would indicate a problem
- Success criteria

### 3. Monitor Continuously

- Set up alerts before experiments
- Monitor metrics during experiments
- Track recovery time

### 4. Document Results

- Record experiment parameters
- Document observed behavior
- Note any issues found
- Track improvements made

### 5. Automate Experiments

- Schedule regular experiments
- Integrate with CI/CD
- Automate rollback on critical failures

## Experiment Scenarios

### Scenario 1: Pod Failure Test

**Objective**: Verify self-healing when a pod fails.

**Steps**:
1. Apply pod failure experiment
2. Monitor service availability
3. Verify pod recreation
4. Check traffic routing

**Expected Result**: Service remains available, pod is recreated automatically.

### Scenario 2: Network Latency Test

**Objective**: Test service behavior under network delays.

**Steps**:
1. Apply network latency experiment
2. Monitor request latency
3. Check timeout behavior
4. Verify circuit breaker activation

**Expected Result**: Service handles delays gracefully, circuit breaker activates if needed.

### Scenario 3: Database Connection Loss

**Objective**: Test application behavior when database is unavailable.

**Steps**:
1. Apply network partition to database
2. Monitor application errors
3. Check retry behavior
4. Verify recovery when database returns

**Expected Result**: Application handles database unavailability gracefully.

## Safety Measures

### 1. Blast Radius

- Limit experiment scope
- Use mode: one for single pod/service
- Set appropriate duration

### 2. Rollback Plan

- Always have a way to stop experiments
- Monitor for critical failures
- Automate rollback if needed

### 3. Scheduling

- Run experiments during low-traffic periods
- Avoid production-critical times
- Schedule during maintenance windows

### 4. Communication

- Notify team before experiments
- Document experiment schedule
- Share results with team

## Integration with CI/CD

### Automated Chaos Testing

```yaml
# Example GitHub Actions workflow
- name: Run Chaos Experiments
  run: |
    kubectl apply -f kubernetes/chaos-mesh/experiments/pod-failure.yaml
    sleep 60
    kubectl delete podchaos pod-failure-example
```

### Pre-Deployment Validation

Run chaos experiments before deploying to production:
1. Deploy to staging
2. Run chaos experiments
3. Validate resilience
4. Proceed to production if tests pass

## Metrics and Reporting

### Key Metrics

- **MTTR (Mean Time To Recovery)**: Average recovery time
- **Failure Detection Time**: Time to detect failure
- **Service Availability**: Uptime during chaos
- **Error Rate**: Errors during experiments

### Reporting

Document:
- Experiment parameters
- Observed behavior
- Issues found
- Improvements made
- Recommendations

---

**Chaos Engineering helps build more resilient systems by finding weaknesses before they cause outages.**
