# Microservices Kubernetes Deployment

This directory contains Kubernetes manifests and deployment scripts for the microservices application.

## 🏗️ Architecture

The application consists of three microservices:

- **Frontend Service** (Port 3000): Web UI for interacting with the backend services
- **User Service** (Port 8081): API service for user management
- **Task Service** (Port 8082): API service for task management

## 📁 File Structure

```
k8s/
├── namespace.yaml                 # Namespace definition
├── frontend-configmap.yaml       # Configuration for frontend service URLs
├── frontend-deployment.yaml      # Frontend deployment and service
├── user-service-deployment.yaml  # User service deployment and service
├── task-service-deployment.yaml  # Task service deployment and service
├── ingress.yaml                  # Ingress for external access
├── deploy.sh                     # Deployment script
├── cleanup.sh                    # Cleanup script
└── README.md                     # This file
```

## 🚀 Quick Start

### Prerequisites

- Kubernetes cluster (local or cloud)
- `kubectl` configured to access your cluster
- Docker installed and running
- Ingress controller (optional, for external access)

### Deployment

1. **Make scripts executable:**
   ```bash
   chmod +x deploy.sh cleanup.sh
   ```

2. **Deploy the application:**
   ```bash
   ./deploy.sh
   ```

3. **Access the application:**
   - Via LoadBalancer: Check the external IP of the frontend service
   - Via Ingress: Add `microservices.local` to your `/etc/hosts` file pointing to your cluster IP

### Cleanup

To remove all resources:
```bash
./cleanup.sh
```

## 🔧 Manual Deployment

If you prefer to deploy manually:

```bash
# Create namespace
kubectl apply -f namespace.yaml

# Apply ConfigMap
kubectl apply -f frontend-configmap.yaml

# Deploy services
kubectl apply -f user-service-deployment.yaml
kubectl apply -f task-service-deployment.yaml
kubectl apply -f frontend-deployment.yaml

# Apply Ingress (optional)
kubectl apply -f ingress.yaml
```

## 📊 Monitoring

### Check Deployment Status
```bash
kubectl get pods -n microservices-demo
kubectl get services -n microservices-demo
kubectl get ingress -n microservices-demo
```

### View Logs
```bash
# Frontend logs
kubectl logs -f deployment/frontend -n microservices-demo

# User service logs
kubectl logs -f deployment/user-service -n microservices-demo

# Task service logs
kubectl logs -f deployment/task-service -n microservices-demo
```

### Port Forwarding (for local access)
```bash
# Frontend
kubectl port-forward service/frontend 8080:80 -n microservices-demo

# User service
kubectl port-forward service/user-service 8081:8081 -n microservices-demo

# Task service
kubectl port-forward service/task-service 8082:8082 -n microservices-demo
```

## 🔍 Troubleshooting

### Common Issues

1. **Images not found:**
   - Ensure Docker images are built: `docker build -t <service>:latest ./<service>`
   - For remote clusters, push images to a registry and update image references

2. **Services not accessible:**
   - Check if pods are running: `kubectl get pods -n microservices-demo`
   - Verify service endpoints: `kubectl get endpoints -n microservices-demo`

3. **Ingress not working:**
   - Ensure Ingress controller is installed
   - Check Ingress status: `kubectl describe ingress -n microservices-demo`

### Debug Commands

```bash
# Describe resources for detailed information
kubectl describe pod <pod-name> -n microservices-demo
kubectl describe service <service-name> -n microservices-demo

# Check events
kubectl get events -n microservices-demo --sort-by='.lastTimestamp'

# Test service connectivity
kubectl run test-pod --image=busybox -it --rm --restart=Never -n microservices-demo -- wget -O- http://user-service:8081/users
```

## 🔒 Security Considerations

- The current setup uses default Kubernetes security settings
- For production, consider:
  - Network policies to restrict pod-to-pod communication
  - Resource limits and requests (already configured)
  - Security contexts for containers
  - TLS termination for HTTPS

## 📈 Scaling

To scale services:
```bash
# Scale user service to 3 replicas
kubectl scale deployment user-service --replicas=3 -n microservices-demo

# Scale task service to 3 replicas
kubectl scale deployment task-service --replicas=3 -n microservices-demo

# Scale frontend to 3 replicas
kubectl scale deployment frontend --replicas=3 -n microservices-demo
```

## 🔄 Updates

To update the application:

1. Build new Docker images
2. Update image tags in deployment files
3. Apply the updated deployments:
   ```bash
   kubectl apply -f user-service-deployment.yaml
   kubectl apply -f task-service-deployment.yaml
   kubectl apply -f frontend-deployment.yaml
   ```

The deployments will perform rolling updates automatically. 