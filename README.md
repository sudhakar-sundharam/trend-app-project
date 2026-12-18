# Trend App - CI/CD on Amazon EKS

A React application containerized with Docker and deployed to Amazon EKS using Jenkins CI/CD pipeline, with Prometheus and Grafana for monitoring.

## Architecture Flow

GitHub -> Jenkins -> DockerHub -> Amazon EKS -> LoadBalancer -> User
                                      |
                                      -> Prometheus + Grafana (Monitoring)

## Tech Stack

- Frontend: React (Nginx)
- Container: Docker
- CI/CD: Jenkins
- Orchestration: Kubernetes on Amazon EKS
- Monitoring: Prometheus, Grafana
- Cloud: AWS (ap-south-1)

## Jenkins Pipeline Stages

1. Checkout
2. Build Docker Image
3. Push to DockerHub
4. Deploy to EKS
5. Monitoring Setup - Prometheus + Grafana

## Kubernetes Files

- `deployment.yaml` - App deployment (2 replicas)
- `service.yaml` - LoadBalancer service
- `monitoring.yaml` - Prometheus & Grafana

## Live Application

http://ac3514dc827124aaabdc815f7f544745-551900433.ap-south-1.elb.amazonaws.com
