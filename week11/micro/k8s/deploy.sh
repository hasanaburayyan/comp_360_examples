#!/bin/bash

# Microservices Kubernetes Deployment Script
set -e

echo "🚀 Starting Kubernetes deployment for microservices..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed or not in PATH"
    exit 1
fi

# Check if docker is available
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed or not in PATH"
    exit 1
fi

print_status "Building Docker images..."

# Build images
print_status "Building frontend image..."
docker build -t frontend:latest ./frontend

print_status "Building user-service image..."
docker build -t user-service:latest ./user-service

print_status "Building task-service image..."
docker build -t task-service:latest ./task-service

print_status "Creating namespace..."
kubectl apply -f namespace.yaml

print_status "Applying ConfigMap..."
kubectl apply -f frontend-configmap.yaml

print_status "Deploying user-service..."
kubectl apply -f user-service-deployment.yaml

print_status "Deploying task-service..."
kubectl apply -f task-service-deployment.yaml

print_status "Deploying frontend..."
kubectl apply -f frontend-deployment.yaml

print_status "Applying Ingress..."
kubectl apply -f ingress.yaml

print_status "Waiting for deployments to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/user-service -n microservices-demo
kubectl wait --for=condition=available --timeout=300s deployment/task-service -n microservices-demo
kubectl wait --for=condition=available --timeout=300s deployment/frontend -n microservices-demo

print_status "Getting service information..."
echo ""
echo "📊 Deployment Status:"
kubectl get pods -n microservices-demo
echo ""
echo "🌐 Services:"
kubectl get services -n microservices-demo
echo ""
echo "🔗 Ingress:"
kubectl get ingress -n microservices-demo

print_status "Deployment completed successfully!"
print_warning "Note: You may need to update your /etc/hosts file to include 'microservices.local' pointing to your cluster IP"
print_warning "Or access the frontend via LoadBalancer IP if available"

echo ""
print_status "To check logs:"
echo "  kubectl logs -f deployment/frontend -n microservices-demo"
echo "  kubectl logs -f deployment/user-service -n microservices-demo"
echo "  kubectl logs -f deployment/task-service -n microservices-demo"

echo ""
print_status "To delete the deployment:"
echo "  kubectl delete namespace microservices-demo" 