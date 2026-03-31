docker run -d --name frontend -p 3000:3000 frontend-image
docker run -d --name user-service -p 8081:8081 user-service-image
docker run -d --name task-service -p 8082:8082 task-service-image
