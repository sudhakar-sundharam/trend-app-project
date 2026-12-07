# Trendify - DevOps Project

## Architecture
GitHub -> Jenkins -> DockerHub -> Kubernetes -> App

## Note on EKS
AWS Organization SCP blocked EKS (eks:ListClusters denied).
So deployed on Kind (Local Kubernetes on EC2) using same
deployment.yaml and service.yaml meant for EKS.

## How to Run
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
kubectl port-forward --address 0.0.0.0 svc/trend-app-service 8081:80

## Access
App: http://16.176.199.187:8081
Jenkins: http://16.176.199.187:8080
Grafana: http://16.176.199.187:3000

## Screenshots
- kubectl get pods / svc
- App on 8081
- Jenkins Pipeline Success
- Grafana Dashboard
