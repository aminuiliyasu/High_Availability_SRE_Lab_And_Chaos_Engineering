#!/bin/bash

# High-Availability SRE Lab & Chaos Engineering Setup Script
# This script automates the deployment of the entire platform

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"
KUBERNETES_DIR="${PROJECT_ROOT}/kubernetes"

# Functions
print_step() {
    echo -e "${GREEN}[STEP]${NC} $1"
}

print_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_command() {
    if ! command -v $1 &> /dev/null; then
        print_error "$1 is not installed. Please install it first."
        exit 1
    fi
}

# Check prerequisites
print_step "Checking prerequisites..."
check_command terraform
check_command kubectl
check_command gcloud
check_command istioctl

# Check if kubectl is configured
if ! kubectl cluster-info &> /dev/null; then
    print_error "kubectl is not configured. Please configure it first."
    exit 1
fi

print_info "All prerequisites are installed."

# Step 1: Deploy Infrastructure (optional, if not already deployed)
read -p "Deploy infrastructure with Terraform? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_step "Deploying infrastructure with Terraform..."
    cd "${TERRAFORM_DIR}"
    terraform init
    terraform plan
    read -p "Apply Terraform changes? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        terraform apply -auto-approve
        print_info "Infrastructure deployed. Please configure kubectl:"
        print_info "$(terraform output -raw get_credentials_command)"
        read -p "Press enter after configuring kubectl..."
    fi
fi

# Step 2: Install Istio
print_step "Installing Istio Service Mesh..."
istioctl install --set profile=default -y
kubectl label namespace default istio-injection=enabled --overwrite
print_info "Istio installed and enabled for default namespace."

# Step 3: Deploy Observability Stack
print_step "Deploying Observability Stack..."
kubectl create namespace observability --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace observability istio-injection=enabled --overwrite
kubectl apply -f "${KUBERNETES_DIR}/observability/prometheus/"
kubectl apply -f "${KUBERNETES_DIR}/observability/grafana/"
kubectl apply -f "${KUBERNETES_DIR}/observability/loki/"
print_info "Waiting for observability stack to be ready..."
kubectl wait --for=condition=ready pod -l app=prometheus -n observability --timeout=300s || true
kubectl wait --for=condition=ready pod -l app=grafana -n observability --timeout=300s || true
kubectl wait --for=condition=ready pod -l app=loki -n observability --timeout=300s || true
print_info "Observability stack deployed."

# Step 4: Deploy Microservices
print_step "Deploying Microservices..."
kubectl apply -f "${KUBERNETES_DIR}/microservices/database/"
kubectl apply -f "${KUBERNETES_DIR}/microservices/backend/"
kubectl apply -f "${KUBERNETES_DIR}/microservices/frontend/"
print_info "Waiting for microservices to be ready..."
kubectl wait --for=condition=ready pod -l app=database --timeout=300s || true
kubectl wait --for=condition=ready pod -l app=backend --timeout=300s || true
kubectl wait --for=condition=ready pod -l app=frontend --timeout=300s || true
print_info "Microservices deployed."

# Step 5: Configure Istio Gateway and Virtual Services
print_step "Configuring Istio Gateway and Virtual Services..."
kubectl apply -f "${KUBERNETES_DIR}/istio/gateway.yaml"
kubectl apply -f "${KUBERNETES_DIR}/istio/virtualservice.yaml"
kubectl apply -f "${KUBERNETES_DIR}/istio/destinationrule.yaml"
print_info "Istio configuration applied."

# Step 6: Configure SLI/SLO Monitoring
print_step "Configuring SLI/SLO Monitoring..."
kubectl apply -f "${KUBERNETES_DIR}/slo/"
print_info "SLI/SLO configuration applied."

# Step 7: Install Chaos Mesh (setup namespace and RBAC)
print_step "Setting up Chaos Mesh..."
kubectl create namespace chaos-mesh --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f "${KUBERNETES_DIR}/chaos-mesh/install.yaml"
print_info "Chaos Mesh namespace and RBAC configured."
print_info "Note: For full Chaos Mesh installation, run:"
print_info "curl -sSL https://mirrors.chaos-mesh.org/latest/crd.yaml | kubectl apply -f -"
print_info "helm repo add chaos-mesh https://charts.chaos-mesh.org"
print_info "helm install chaos-mesh chaos-mesh/chaos-mesh --namespace=chaos-mesh"

# Step 8: Configure Canary Deployments
print_step "Configuring Canary Deployment..."
kubectl apply -f "${KUBERNETES_DIR}/canary/"
print_info "Canary deployment configuration applied."

# Summary
print_step "Setup Complete!"
echo ""
print_info "Access Points:"
echo "  - Grafana: kubectl port-forward -n observability svc/grafana 3000:3000"
echo "  - Prometheus: kubectl port-forward -n observability svc/prometheus 9090:9090"
echo "  - Frontend: kubectl get svc frontend -o jsonpath='{.status.loadBalancer.ingress[0].ip}'"
echo ""
print_info "Useful Commands:"
echo "  - Check pods: kubectl get pods --all-namespaces"
echo "  - Check Istio: istioctl proxy-status"
echo "  - Check services: kubectl get svc"
echo ""
print_info "Next Steps:"
echo "  1. Access Grafana and configure dashboards"
echo "  2. Run chaos experiments: kubectl apply -f ${KUBERNETES_DIR}/chaos-mesh/experiments/"
echo "  3. Test canary deployments"
echo "  4. Monitor SLI/SLO metrics"
