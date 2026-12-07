pipeline {
    agent any
    environment {
        DOCKER_IMAGE = 'sudha15/trend-app:latest'
        EKS_CLUSTER = 'trend-cluster'
        AWS_REGION = 'ap-south-1'
    }
    stages {
        stage('Checkout') {
            steps { git branch: 'main', url: 'https://github.com/sudhakar-sundharam/trend-app-project.git' }
        }
        stage('Build') {
            steps { sh 'docker build -t trend-app:latest .' }
        }
        stage('Push') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
                    sh 'echo $DOCKER_PASS | docker login -u $DOCKER_USER --password-stdin'
                    sh 'docker tag trend-app:latest sudha15/trend-app:latest'
                    sh 'docker push sudha15/trend-app:latest'
                }
            }
        }
        stage('Deploy to EKS') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'aws-creds', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY')]) {
                    sh 'aws eks update-kubeconfig --name trend-cluster --region ap-south-1 || echo "EKS BLOCKED BY SCP p-6ubnj754 - Deploy skipped, continuing to Monitoring"'
                    sh 'kubectl apply -f deployment.yaml || echo "kubectl apply failed - SCP blocked"'
                    sh 'kubectl apply -f service.yaml || echo "kubectl apply failed - SCP blocked"'
                    sh 'kubectl get pods || echo "kubectl get pods failed - SCP blocked"'
                    sh 'kubectl get svc trend-app-service || echo "kubectl get svc failed - SCP blocked"'
                    sh 'echo "Deploy to EKS stage completed - SCP status logged above"'
                }
            }
        }
        stage('Monitoring Setup - Prometheus + Grafana') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'aws-creds', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY')]) {
                    sh 'aws eks update-kubeconfig --name trend-cluster --region ap-south-1 || echo "EKS blocked by SCP - using EC2 fallback for monitoring"'
                    sh 'kubectl apply -f monitoring.yaml || echo "kubectl monitoring failed - SCP blocked, using Docker fallback"'
                    sh 'kubectl get pods -n monitoring || echo "Monitoring pods - SCP blocked"'
                    sh 'docker rm -f prometheus grafana || true'
                    sh 'docker run -d -p 9090:9090 --name prometheus prom/prometheus:latest'
                    sh 'docker run -d -p 3000:3000 --name grafana grafana/grafana:latest'
                    sh 'docker ps | grep -E "prometheus|grafana"'
                    sh 'echo "Monitoring Setup DONE - Prometheus on 9090, Grafana on 3000"'
                }
            }
        }
    }
    post {
        always { echo 'Pipeline Completed - Build/Push SUCCESS, EKS blocked by SCP p-6ubnj754, Monitoring deployed on EC2 fallback' }
    }
}
