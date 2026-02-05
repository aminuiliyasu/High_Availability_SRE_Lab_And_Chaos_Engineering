# High-Availability SRE Lab & Chaos Engineering

A production-grade Kubernetes platform demonstrating Site Reliability Engineering (SRE) practices, comprehensive observability, chaos engineering, and progressive delivery with canary deployments.

## Project Overview

This project showcases enterprise-level SRE practices including:

- **Multi-Tier Microservices Architecture**: Production-ready microservices with frontend, backend, and database layers
- **Istio Service Mesh**: Advanced traffic management, mTLS encryption, and service-to-service security
- **Comprehensive Observability**: Prometheus, Grafana, and Loki for metrics, dashboards, and logs
- **SLI/SLO Monitoring**: Service Level Indicators and Objectives targeting 99.9% availability
- **Chaos Engineering**: Chaos Mesh for validating system resilience through controlled failures
- **Progressive Delivery**: Canary deployments with automated rollbacks based on real-time health metrics

## Architecture

```
GitHub Repo (Terraform, K8s manifests)
    |
    | (deploy)
    v
GKE Cluster
    |
    +-- Istio Service Mesh
    |   +-- Gateway (ingress)
    |   +-- VirtualService (routing)
    |   +-- DestinationRule (mTLS, circuit breaking)
    |
    +-- Application Services
    |   Frontend -> Backend -> Database
    |   (all traffic via Istio, mTLS enabled)
    |
    +-- Observability
    |   Prometheus (metrics) -> Grafana (dashboards)
    |   Loki (logs) -> Grafana
    |
    +-- Chaos Engineering
    |   Chaos Mesh (pod failures, network latency)
    |
    +-- Progressive Delivery
        Canary deployments (10% -> 25% -> 50% -> 100%)
        Automated rollback based on SLI/SLO metrics
        Target: 99.9% availability
```

## Project Structure

```
.
├── terraform/                 # Infrastructure as Code
│   ├── main.tf               # Main GKE cluster configuration
│   ├── variables.tf          # Variable definitions
│   ├── outputs.tf            # Output values
│   └── terraform.tfvars.example
├── kubernetes/               # Kubernetes manifests
│   ├── istio/                # Istio Service Mesh installation
│   │   ├── install.yaml
│   │   ├── gateway.yaml
│   │   ├── virtualservice.yaml
│   │   └── destinationrule.yaml
│   ├── microservices/        # Multi-tier microservices
│   │   ├── frontend/
│   │   ├── backend/
│   │   └── database/
│   ├── observability/        # Observability stack
│   │   ├── prometheus/
│   │   ├── grafana/
│   │   └── loki/
│   ├── slo/                  # SLI/SLO definitions
│   │   ├── sli-config.yaml
│   │   └── slo-targets.yaml
│   ├── chaos-mesh/           # Chaos Mesh installation
│   │   ├── install.yaml
│   │   └── experiments/
│   └── canary/               # Canary deployment configs
│       ├── canary-deployment.yaml
│       └── rollback-policy.yaml
├── docs/                     # Documentation
│   ├── architecture.md
│   ├── observability.md
│   ├── chaos-engineering.md
│   └── canary-deployments.md
├── scripts/                  # Setup scripts
│   └── setup.sh
├── README.md
├── QUICKSTART.md
└── PROJECT_SUMMARY.md
```

## Quick Start

### Prerequisites

- Terraform >= 1.0
- kubectl >= 1.24
- gcloud CLI (for GKE)
- istioctl (for Istio)
- Docker (for local testing)

### 1. Infrastructure Setup

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 2. Configure kubectl

```bash
gcloud container clusters get-credentials sre-lab-cluster \
  --location us-central1-a \
  --project sre-lab-project
```

### 3. Install Istio Service Mesh

```bash
istioctl install --set profile=default -y
kubectl label namespace default istio-injection=enabled
kubectl apply -f kubernetes/istio/
```

### 4. Deploy Observability Stack

```bash
kubectl create namespace observability
kubectl apply -f kubernetes/observability/
```

### 5. Deploy Microservices

```bash
kubectl apply -f kubernetes/microservices/
```

### 6. Install Chaos Mesh

```bash
kubectl create namespace chaos-mesh
kubectl apply -f kubernetes/chaos-mesh/
```

### 7. Configure Canary Deployments

```bash
kubectl apply -f kubernetes/canary/
```

## Key Features

### 1. Multi-Tier Microservices Architecture

- **Frontend Service**: User-facing application layer
- **Backend Service**: Business logic and API layer
- **Database Service**: Data persistence layer
- All services communicate through Istio service mesh with mTLS

### 2. Istio Service Mesh

- **mTLS Encryption**: All service-to-service communication is encrypted
- **Traffic Management**: Advanced routing, load balancing, and circuit breaking
- **Service Discovery**: Automatic service registration and discovery
- **Security Policies**: Fine-grained access control between services

### 3. Comprehensive Observability

#### Prometheus
- Metrics collection from all services
- Service-level metrics (latency, error rate, throughput)
- Infrastructure metrics (CPU, memory, network)

#### Grafana
- Pre-configured dashboards for:
  - Service health and availability
  - SLI/SLO monitoring
  - Error rates and latency
  - Resource utilization

#### Loki
- Centralized log aggregation
- Log correlation with metrics
- Distributed tracing support

### 4. SLI/SLO Monitoring

- **Availability SLI**: Uptime percentage (target: 99.9%)
- **Latency SLI**: P95 latency < 200ms
- **Error Rate SLI**: Error rate < 0.1%
- Automated alerting when SLOs are at risk
- Error budget tracking and burn rate monitoring

### 5. Chaos Engineering

Chaos Mesh experiments include:
- **Pod Failures**: Random pod termination to test self-healing
- **Network Latency**: Simulate network delays
- **Network Partition**: Test service resilience to network splits
- **CPU/Memory Stress**: Resource exhaustion scenarios
- **DNS Failures**: Test DNS resolution failures

### 6. Canary Deployments

- **Progressive Traffic Shifting**: Gradually shift traffic from old to new version
- **Automated Rollbacks**: Rollback based on:
  - Error rate thresholds
  - Latency degradation
  - Custom health metrics
- **Real-time Monitoring**: Continuous health checks during canary rollout

## Service Level Objectives (SLOs)

### Target: 99.9% Availability

- **Availability Window**: 30-day rolling window
- **Error Budget**: 0.1% (43.2 minutes per month)
- **Measurement**: Successful requests / Total requests
- **Alerting**: Alert when error budget burn rate exceeds threshold

### Additional SLOs

- **Latency**: 95% of requests complete in < 200ms
- **Error Rate**: < 0.1% of requests result in errors
- **Throughput**: Handle minimum 1000 requests/second

## Chaos Engineering Experiments

### Example: Pod Failure Test

```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: PodChaos
metadata:
  name: pod-failure-example
spec:
  action: pod-failure
  mode: one
  selector:
    namespaces:
      - default
    labelSelectors:
      app: backend
  duration: "30s"
```

### Example: Network Latency Test

```yaml
apiVersion: chaos-mesh.org/v1alpha1
kind: NetworkChaos
metadata:
  name: network-latency-example
spec:
  action: delay
  mode: one
  selector:
    namespaces:
      - default
    labelSelectors:
      app: backend
  delay:
    latency: "100ms"
  duration: "5m"
```

## Canary Deployment Workflow

1. **Deploy New Version**: Deploy new version alongside existing version
2. **Initial Traffic Split**: Route 10% of traffic to new version
3. **Monitor Metrics**: 
   - Error rate
   - Latency
   - Custom health checks
4. **Gradual Increase**: If healthy, increase to 25%, 50%, 100%
5. **Automated Rollback**: If metrics degrade, automatically rollback to previous version

## Monitoring & Dashboards

### Grafana Dashboards

Access Grafana at: `http://<grafana-service>/`

Pre-configured dashboards:
- **Service Overview**: Overall health of all services
- **SLI/SLO Dashboard**: Real-time SLO compliance and error budgets
- **Chaos Experiments**: Status and impact of chaos experiments
- **Canary Deployment**: Traffic split and health metrics
- **Infrastructure**: Cluster and node metrics

## Key Concepts Demonstrated

1. **Service Mesh**: Advanced traffic management and security
2. **Observability**: Metrics, logs, and traces for full visibility
3. **SRE Practices**: SLI/SLO definition and monitoring
4. **Chaos Engineering**: Proactive failure testing
5. **Progressive Delivery**: Safe, incremental deployments
6. **High Availability**: Multi-tier architecture with redundancy

## Learning Path

### Week 1: Service Mesh & Microservices
1. Understand Istio architecture
2. Deploy multi-tier microservices
3. Configure mTLS and traffic policies

### Week 2: Observability
1. Set up Prometheus for metrics
2. Configure Grafana dashboards
3. Integrate Loki for log aggregation

### Week 3: SLI/SLO & Monitoring
1. Define SLIs and SLOs
2. Set up error budget tracking
3. Configure alerting policies

### Week 4: Chaos Engineering
1. Install and configure Chaos Mesh
2. Run pod failure experiments
3. Test network latency scenarios

### Week 5: Progressive Delivery
1. Set up canary deployments
2. Configure automated rollbacks
3. Monitor deployment health

## Testing

### Validate Infrastructure

```bash
cd terraform
terraform validate
terraform fmt -check
```

### Test Kubernetes Manifests

```bash
kubectl apply --dry-run=client -f kubernetes/
```

### Run Chaos Experiment

```bash
kubectl apply -f kubernetes/chaos-mesh/experiments/pod-failure.yaml
kubectl get podchaos
```

### Monitor Canary Deployment

```bash
kubectl get virtualservice -n default
istioctl proxy-status
```

## Best Practices Implemented

- **Service Mesh**: All inter-service communication through Istio
- **Security**: mTLS encryption for all service-to-service traffic
- **Observability**: Comprehensive metrics, logs, and traces
- **Reliability**: Chaos engineering for resilience validation
- **Progressive Delivery**: Safe deployments with automated rollbacks
- **SRE**: SLI/SLO-based monitoring and alerting

## Contributing

This is a learning project. Feel free to:
- Add more microservices
- Create additional chaos experiments
- Enhance Grafana dashboards
- Add more SLO definitions
- Improve documentation

## License

MIT License - feel free to use this for your portfolio!

## Career Impact

This project demonstrates:
- Production Kubernetes expertise
- Service mesh implementation (Istio)
- Comprehensive observability setup
- SRE practices (SLI/SLO)
- Chaos engineering experience
- Progressive delivery implementation

Perfect for showcasing to employers in Big Tech!

---

**Built for learning and career growth**
