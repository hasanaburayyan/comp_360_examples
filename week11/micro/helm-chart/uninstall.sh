#!/bin/bash

# Microservices Helm Chart Uninstall Script
set -e

echo "🧹 Starting Helm uninstall for microservices..."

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
DELETE_NAMESPACE=false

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
        --delete-namespace)
            DELETE_NAMESPACE=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  -r, --release NAME       Release name (default: microservices-demo)"
            echo "  -n, --namespace NAME     Namespace (default: microservices-demo)"
            echo "  --delete-namespace       Delete the namespace after uninstall"
            echo "  -h, --help              Show this help message"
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

print_status "Prerequisites check passed!"

# Check if release exists
if ! helm list -n $NAMESPACE | grep -q $RELEASE_NAME; then
    print_warning "Release '$RELEASE_NAME' not found in namespace '$NAMESPACE'"
    exit 0
fi

# Confirm uninstall
print_warning "This will uninstall the release '$RELEASE_NAME' from namespace '$NAMESPACE'"
read -p "Are you sure you want to continue? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_status "Uninstall cancelled"
    exit 0
fi

# Uninstall with Helm
print_step "Uninstalling Helm release..."

helm uninstall $RELEASE_NAME -n $NAMESPACE

print_status "Helm release uninstalled successfully!"

# Clean up Docker images
print_step "Cleaning up Docker images..."

docker rmi frontend:latest user-service:latest task-service:latest --force 2>/dev/null || true

print_status "Docker images cleaned up!"

# Delete namespace if requested
if [ "$DELETE_NAMESPACE" = true ]; then
    print_step "Deleting namespace..."
    
    if kubectl get namespace $NAMESPACE &> /dev/null; then
        kubectl delete namespace $NAMESPACE
        print_status "Namespace '$NAMESPACE' deleted successfully!"
    else
        print_warning "Namespace '$NAMESPACE' not found"
    fi
fi

print_status "Uninstall completed successfully!" 