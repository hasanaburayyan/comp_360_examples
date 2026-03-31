#!/bin/bash

# Microservices Helm Chart Deployment Script
set -e

echo "🚀 Starting Helm deployment for microservices..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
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

print_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# Default values
RELEASE_NAME="microservices-demo"
NAMESPACE="microservices-demo"
CHART_PATH="."

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -r|--release)
            RELEASE_NAME="$2"
            shift 2
            ;;
        -n|--namespace)
            NAMESPACE="$2"
            shift 2
            ;;
        -c|--chart)
            CHART_PATH="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  -r, --release NAME    Release name (default: microservices-demo)"
            echo "  -n, --namespace NAME  Namespace (default: microservices-demo)"
            echo "  -c, --chart PATH      Chart path (default: current directory)"
            echo "  -h, --help           Show this help message"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Check prerequisites
print_step "Checking prerequisites..."

if ! command -v helm &> /dev/null; then
    print_error "Helm is not installed or not in PATH"
    exit 1
fi

if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed or not in PATH"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed or not in PATH"
    exit 1
fi

# Check if we're in the right directory
if [[ ! -f "Chart.yaml" ]]; then
    print_error "Chart.yaml not found. Please run this script from the helm-chart directory."
    exit 1
fi

print_status "Prerequisites check passed!"

# Build Docker images
print_step "Building Docker images..."

print_status "Building frontend image..."
docker build -t frontend:latest ../frontend

print_status "Building user-service image..."
docker build -t user-service:latest ../user-service

print_status "Building task-service image..."
docker build -t task-service:latest ../task-service

print_status "Docker images built successfully!"

# Check if release already exists
if helm list -n $NAMESPACE | grep -q $RELEASE_NAME; then
    print_warning "Release '$RELEASE_NAME' already exists. Upgrading..."
    UPGRADE_MODE=true
else
    print_status "Installing new release '$RELEASE_NAME'..."
    UPGRADE_MODE=false
fi

# Deploy with Helm
print_step "Deploying with Helm..."

if [ "$UPGRADE_MODE" = true ]; then
    helm upgrade $RELEASE_NAME $CHART_PATH \
        --namespace $NAMESPACE \
        --create-namespace \
        --wait \
        --timeout 10m
else
    helm install $RELEASE_NAME $CHART_PATH \
        --namespace $NAMESPACE \
        --create-namespace \
        --wait \
        --timeout 10m
fi

print_status "Helm deployment completed successfully!"

# Show deployment status
print_step "Deployment Status:"
echo ""
echo "📊 Pods:"
kubectl get pods -n $NAMESPACE -l "app.kubernetes.io/instance=$RELEASE_NAME"

echo ""
echo "🌐 Services:"
kubectl get services -n $NAMESPACE -l "app.kubernetes.io/instance=$RELEASE_NAME"

echo ""
echo "🔗 Ingress:"
kubectl get ingress -n $NAMESPACE -l "app.kubernetes.io/instance=$RELEASE_NAME"

# Get external IP if LoadBalancer is used
FRONTEND_SERVICE=$(kubectl get svc -n $NAMESPACE -l "app.kubernetes.io/instance=$RELEASE_NAME,app=frontend" -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || echo "")
if [ ! -z "$FRONTEND_SERVICE" ]; then
    EXTERNAL_IP=$(kubectl get svc $FRONTEND_SERVICE -n $NAMESPACE -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "")
    if [ ! -z "$EXTERNAL_IP" ]; then
        echo ""
        print_status "🌍 External Access:"
        echo "  Frontend: http://$EXTERNAL_IP"
    fi
fi

print_status "Deployment completed successfully!"
print_warning "Note: You may need to update your /etc/hosts file to include 'microservices.local' pointing to your cluster IP"
print_warning "Or access the frontend via LoadBalancer IP if available"

echo ""
print_status "Useful commands:"
echo "  # Check logs:"
echo "  kubectl logs -f deployment/$RELEASE_NAME-frontend -n $NAMESPACE"
echo "  kubectl logs -f deployment/$RELEASE_NAME-user-service -n $NAMESPACE"
echo "  kubectl logs -f deployment/$RELEASE_NAME-task-service -n $NAMESPACE"
echo ""
echo "  # Port forwarding:"
echo "  kubectl port-forward service/$RELEASE_NAME-frontend 8080:80 -n $NAMESPACE"
echo ""
echo "  # Uninstall:"
echo "  helm uninstall $RELEASE_NAME -n $NAMESPACE" 