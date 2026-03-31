# Microservices Demo - Helm Chart

This Helm chart deploys a complete microservices application with frontend, user-service, and task-service components.

## 🏗️ Architecture

The chart deploys three microservices:

- **Frontend Service**: Web UI for interacting with backend services
- **User Service**: API service for user management (port 8081)
- **Task Service**: API service for task management (port 8082)

## 📁 Chart Structure

```
helm-chart/
├── Chart.yaml                 # Chart metadata
├── values.yaml                # Default values
├── values-dev.yaml            # Development environment values
├── values-prod.yaml           # Production environment values
├── deploy.sh                  # Deployment script
├── uninstall.sh               # Uninstall script
├── README.md                  # This file
└── templates/                 # Kubernetes templates
    ├── _helpers.tpl           # Common template functions
    ├── namespace.yaml         # Namespace definition
    ├── configmap.yaml         # Configuration
    ├── frontend-deployment.yaml
    ├── frontend-service.yaml
    ├── user-service-deployment.yaml
    ├── user-service-service.yaml
    ├── task-service-deployment.yaml
    ├── task-service-service.yaml
    ├── ingress.yaml           # Ingress configuration
    └── network-policies.yaml  # Network security policies
```

## 🚀 Quick Start

### Prerequisites

- Kubernetes cluster
- Helm 3.x
- kubectl configured
- Docker (for building images)

### Basic Deployment

1. **Navigate to the helm-chart directory:**
   ```bash
   cd week11/micro/helm-chart
   ```

2. **Deploy using the script:**
   ```bash
   chmod +x deploy.sh
   ./deploy.sh
   ```

3. **Or deploy manually:**
   ```bash
   # Build images first
   docker build -t frontend:latest ../frontend
   docker build -t user-service:latest ../user-service
   docker build -t task-service:latest ../task-service
   
   # Install the chart
   helm install microservices-demo . --namespace microservices-demo --create-namespace
   ```

### Environment-Specific Deployments

#### Development Environment
```bash
helm install microservices-demo . -f values-dev.yaml --namespace microservices-demo --create-namespace
```

#### Production Environment
```bash
helm install microservices-demo . -f values-prod.yaml --namespace microservices-demo --create-namespace
```

## ⚙️ Configuration

### Key Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `frontend.replicaCount` | Number of frontend replicas | `2` |
| `frontend.service.type` | Frontend service type | `LoadBalancer` |
| `userService.replicaCount` | Number of user service replicas | `2` |
| `taskService.replicaCount` | Number of task service replicas | `2` |
| `networkPolicies.enabled` | Enable network policies | `true` |
| `frontend.ingress.enabled` | Enable ingress | `true` |

### Custom Values

Create a custom values file:

```yaml
# my-values.yaml
frontend:
  replicaCount: 5
  resources:
    limits:
      cpu: 200m
      memory: 256Mi

userService:
  replicaCount: 3
  image:
    tag: "v1.2.0"
```

Deploy with custom values:
```bash
helm install microservices-demo . -f my-values.yaml
```

## 🔧 Advanced Usage

### Upgrading the Release

```bash
# Update values and upgrade
helm upgrade microservices-demo . -f values-prod.yaml

# Upgrade with custom values
helm upgrade microservices-demo . --set frontend.replicaCount=5
```

### Rolling Back

```bash
# List releases
helm list -n microservices-demo

# Rollback to previous version
helm rollback microservices-demo 1 -n microservices-demo
```

### Scaling Services

```bash
# Scale frontend to 5 replicas
kubectl scale deployment microservices-demo-frontend --replicas=5 -n microservices-demo

# Scale user service to 3 replicas
kubectl scale deployment microservices-demo-user-service --replicas=3 -n microservices-demo
```

## 📊 Monitoring and Debugging

### Check Deployment Status
```bash
# Check pods
kubectl get pods -n microservices-demo

# Check services
kubectl get services -n microservices-demo

# Check ingress
kubectl get ingress -n microservices-demo
```

### View Logs
```bash
# Frontend logs
kubectl logs -f deployment/microservices-demo-frontend -n microservices-demo

# User service logs
kubectl logs -f deployment/microservices-demo-user-service -n microservices-demo

# Task service logs
kubectl logs -f deployment/microservices-demo-task-service -n microservices-demo
```

### Port Forwarding
```bash
# Access frontend locally
kubectl port-forward service/microservices-demo-frontend 8080:80 -n microservices-demo

# Access user service locally
kubectl port-forward service/microservices-demo-user-service 8081:8081 -n microservices-demo

# Access task service locally
kubectl port-forward service/microservices-demo-task-service 8082:8082 -n microservices-demo
```

## 🧹 Cleanup

### Using the Script
```bash
chmod +x uninstall.sh
./uninstall.sh
```

### Manual Cleanup
```bash
# Uninstall the release
helm uninstall microservices-demo -n microservices-demo

# Delete namespace (optional)
kubectl delete namespace microservices-demo

# Clean up Docker images
docker rmi frontend:latest user-service:latest task-service:latest
```

## 🔒 Security Features

### Network Policies
The chart includes network policies that:
- Allow frontend to communicate only with user and task services
- Restrict user and task services to accept traffic only from frontend
- Prevent unauthorized access between services

### Security Context
Production values include:
- Non-root user execution
- Proper file system permissions
- Resource limits and requests

## 🌐 External Access

### LoadBalancer
The frontend service is exposed via LoadBalancer by default:
```bash
kubectl get svc microservices-demo-frontend -n microservices-demo
```

### Ingress
For production, configure ingress with your domain:
```yaml
frontend:
  ingress:
    hosts:
      - host: microservices.yourdomain.com
```

### NodePort (Development)
For local development, use NodePort:
```bash
helm install microservices-demo . -f values-dev.yaml
```

## 🔄 CI/CD Integration

### GitHub Actions Example
```yaml
name: Deploy to Kubernetes
on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    
    - name: Build and push images
      run: |
        docker build -t your-registry/frontend:${{ github.sha }} ./frontend
        docker build -t your-registry/user-service:${{ github.sha }} ./user-service
        docker build -t your-registry/task-service:${{ github.sha }} ./task-service
        docker push your-registry/frontend:${{ github.sha }}
        docker push your-registry/user-service:${{ github.sha }}
        docker push your-registry/task-service:${{ github.sha }}
    
    - name: Deploy with Helm
      run: |
        helm upgrade --install microservices-demo ./helm-chart \
          --namespace microservices-demo \
          --create-namespace \
          --set frontend.image.tag=${{ github.sha }} \
          --set userService.image.tag=${{ github.sha }} \
          --set taskService.image.tag=${{ github.sha }}
```

## 🐛 Troubleshooting

### Common Issues

1. **Images not found:**
   ```bash
   # Check if images exist
   docker images | grep -E "(frontend|user-service|task-service)"
   
   # Rebuild images
   docker build -t frontend:latest ../frontend
   ```

2. **Pods not starting:**
   ```bash
   # Check pod events
   kubectl describe pod <pod-name> -n microservices-demo
   
   # Check pod logs
   kubectl logs <pod-name> -n microservices-demo
   ```

3. **Services not accessible:**
   ```bash
   # Check service endpoints
   kubectl get endpoints -n microservices-demo
   
   # Test service connectivity
   kubectl run test-pod --image=busybox -it --rm --restart=Never -n microservices-demo -- wget -O- http://microservices-demo-user-service:8081/users
   ```

### Debug Commands
```bash
# Get all resources
kubectl get all -n microservices-demo

# Describe specific resources
kubectl describe deployment microservices-demo-frontend -n microservices-demo

# Check events
kubectl get events -n microservices-demo --sort-by='.lastTimestamp'

# Validate Helm chart
helm template microservices-demo . --debug
```

## 📈 Scaling and Performance

### Horizontal Pod Autoscaler
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: frontend-hpa
  namespace: microservices-demo
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: microservices-demo-frontend
  minReplicas: 2
  maxReplicas: 10
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
```

### Resource Optimization
- Adjust CPU and memory limits based on actual usage
- Use resource requests to ensure proper scheduling
- Monitor resource usage with `kubectl top pods`

## 📚 Additional Resources

- [Helm Documentation](https://helm.sh/docs/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- [Ingress Controllers](https://kubernetes.io/docs/concepts/services-networking/ingress-controllers/) 



====

Steps: 

kind create cluster

kind load docker-image frontend:latest
kind load docker-image task-service:latest
kind load docker-image user-service:latest

- helm install microservices-demo . --namespace microservices-demo --create-namespace
- helm uninstall microservices-demo -n microservices-demo