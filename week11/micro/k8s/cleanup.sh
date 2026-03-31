#!/bin/bash

# Microservices Kubernetes Cleanup Script
set -e

echo "🧹 Starting cleanup of microservices deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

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

print_status "Deleting namespace and all resources..."
kubectl delete namespace microservices-demo --ignore-not-found=true

print_status "Cleaning up Docker images..."
docker rmi frontend:latest user-service:latest task-service:latest --force 2>/dev/null || true

print_status "Cleanup completed successfully!" 