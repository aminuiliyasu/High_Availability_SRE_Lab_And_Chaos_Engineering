# Quick Start Guide

This guide will help you quickly set up and deploy the High-Availability SRE Lab & Chaos Engineering platform.

## Prerequisites

Before starting, ensure you have the following installed:

- **Terraform** >= 1.0
- **kubectl** >= 1.24
- **gcloud CLI** (for GKE)
- **istioctl** (Istio command-line tool)
- **Docker** (for local testing)

### Install Prerequisites

#### Install Terraform

```bash
# macOS
brew install terraform

# Linux
wget https://releases.hashicorp.com/terraform/1.6.0/terraform_1.6.0_linux_amd64.zip
unzip terraform_1.6.0_linux_amd64.zip
sudo mv terraform /usr/local/bin/
```

#### Install kubectl

```bash
# macOS
brew install kubectl

# Linux
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

#### Install gcloud CLI

```bash
# Follow official guide: https://cloud.google.com/sdk/docs/install
```

#### Install istioctl

```bash
curl -L https://istio.io/downloadIstio | sh -
cd istio-*
sudo cp bin/istioctl /usr/local/bin/
```

## Step-by-Step Setup

### Step 1: Configure GCP Project

1. Create a new GCP project or use an existing one
2. Enable billing for the project
3. Enable required APIs:

```bash
gcloud services enable container.googleapis.com
gcloud services enable compute.googleapis.com
```

### Step 2: Configure Terraform Variables

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your project details
```

Edit `terraform.tfvars`:

```hcl
project_id     = "your-gcp-project-id"
region         = "us-central1"
zone           = "us-central1-a"
cluster_name   = "sre-lab-cluster"
```

### Step 3: Deploy Infrastructure

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

Wait for the cluster to be created (5-10 minutes).

### Step 4: Configure kubectl

```bash
gcloud container clusters get-credentials sre-lab-cluster \
  --location us-central1-a \
  --project your-gcp-project-id
```

Verify connection:

```bash
kubectl get nodes
```

### Step 5: Install Istio Service Mesh

```bash
# Install Istio
istioctl install --set profile=default -y

# Enable Istio injection for default namespace
kubectl label namespace default istio-injection=enabled

# Verify Istio installation
kubectl get pods -n istio-system
```

### Step 6: Deploy Observability Stack

```bash
# Create observability namespace
kubectl create namespace observability

# Deploy Prometheus
kubectl apply -f kubernetes/observability/prometheus/

# Deploy Grafana
kubectl apply -f kubernetes/observability/grafana/

# Deploy Loki
kubectl apply -f kubernetes/observability/loki/

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=prometheus -n observability --timeout=300s
kubectl wait --for=condition=ready pod -l app=grafana -n observability --timeout=300s
```

### Step 7: Deploy Microservices

```bash
# Deploy database service
kubectl apply -f kubernetes/microservices/database/

# Deploy backend service
kubectl apply -f kubernetes/microservices/backend/

# Deploy frontend service
kubectl apply -f kubernetes/microservices/frontend/

# Verify deployments
kubectl get pods -n default
```

### Step 8: Configure Istio Gateway and Virtual Services

```bash
# Apply Istio Gateway
kubectl apply -f kubernetes/istio/gateway.yaml

# Apply Virtual Services
kubectl apply -f kubernetes/istio/virtualservice.yaml

# Apply Destination Rules
kubectl apply -f kubernetes/istio/destinationrule.yaml
```

### Step 9: Install Chaos Mesh

```bash
# Create chaos-mesh namespace
kubectl create namespace chaos-mesh

# Install Chaos Mesh
kubectl apply -f kubernetes/chaos-mesh/install.yaml

# Wait for Chaos Mesh to be ready
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=chaos-mesh -n chaos-mesh --timeout=300s
```

### Step 10: Configure SLI/SLO Monitoring

```bash
# Apply SLI configuration
kubectl apply -f kubernetes/slo/sli-config.yaml

# Apply SLO targets
kubectl apply -f kubernetes/slo/slo-targets.yaml
```

### Step 11: Set Up Canary Deployment Configuration

```bash
# Apply canary deployment manifests
kubectl apply -f kubernetes/canary/
```

## Verification

### Check Service Status

```bash
# Check all pods
kubectl get pods --all-namespaces

# Check Istio services
istioctl proxy-status

# Check services
kubectl get svc
```

### Access Services

#### Grafana Dashboard

```bash
# Port forward to Grafana
kubectl port-forward -n observability svc/grafana 3000:3000
```

Access at: http://localhost:3000
- Default username: `admin`
- Default password: `admin` (change on first login)

#### Prometheus

```bash
# Port forward to Prometheus
kubectl port-forward -n observability svc/prometheus 9090:9090
```

Access at: http://localhost:9090

#### Frontend Service

```bash
# Get external IP
kubectl get svc frontend -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
```

Or use port-forward:

```bash
kubectl port-forward svc/frontend 8080:80
```

Access at: http://localhost:8080

## Running Chaos Experiments

### Example: Pod Failure Experiment

```bash
# Apply pod failure experiment
kubectl apply -f kubernetes/chaos-mesh/experiments/pod-failure.yaml

# Check experiment status
kubectl get podchaos

# Monitor pod recovery
kubectl get pods -w
```

### Example: Network Latency Experiment

```bash
# Apply network latency experiment
kubectl apply -f kubernetes/chaos-mesh/experiments/network-latency.yaml

# Check experiment status
kubectl get networkchaos
```

## Testing Canary Deployment

1. Deploy a new version of the service:

```bash
kubectl apply -f kubernetes/canary/canary-deployment.yaml
```

2. Monitor traffic split:

```bash
istioctl proxy-status
kubectl get virtualservice
```

3. Check metrics in Grafana:
   - Navigate to Canary Deployment dashboard
   - Monitor error rates and latency

4. If metrics are healthy, gradually increase traffic to new version

## Troubleshooting

### Pods Not Starting

```bash
# Check pod events
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
```

### Istio Issues

```bash
# Check Istio pods
kubectl get pods -n istio-system

# Check Istio configuration
istioctl analyze
```

### Service Mesh Connectivity

```bash
# Check service endpoints
istioctl proxy-config endpoints <pod-name>

# Check mTLS status
istioctl authn tls-check
```

## Next Steps

1. **Explore Grafana Dashboards**: Set up custom dashboards for your services
2. **Run More Chaos Experiments**: Test different failure scenarios
3. **Configure More SLOs**: Add additional service level objectives
4. **Enhance Canary Deployments**: Add more sophisticated rollback policies
5. **Add More Microservices**: Expand the architecture

## Cleanup

To tear down the infrastructure:

```bash
# Delete Kubernetes resources
kubectl delete -f kubernetes/

# Delete Istio
istioctl uninstall --purge

# Delete Terraform infrastructure
cd terraform
terraform destroy
```

## Additional Resources

- [Istio Documentation](https://istio.io/latest/docs/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [Chaos Mesh Documentation](https://chaos-mesh.org/docs/)
- [SRE Book](https://sre.google/sre-book/table-of-contents/)

---

**Happy Learning!**
