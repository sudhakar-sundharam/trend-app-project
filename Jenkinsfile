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
        stage('Build Docker Image') {
            steps { sh 'docker build -t $DOCKER_IMAGE .' }
        }
        stage('Push to DockerHub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
                    sh 'echo $DOCKER_PASS | docker login -u $DOCKER_USER --password-stdin'
                    sh 'docker push $DOCKER_IMAGE'
                }
            }
        }
        stage('Deploy to EKS') {
            steps {
                sh '''
                    aws eks update-kubeconfig --name $EKS_CLUSTER --region $AWS_REGION
                    kubectl apply -f deployment.yaml
                    kubectl apply -f service.yaml
                    kubectl rollout status deployment/trend-app-deployment --timeout=300s
                    kubectl get pods
                    kubectl get svc trend-app-service
                '''
            }
        }
        stage('Monitoring Setup - Prometheus + Grafana') {
            steps {
                sh '''
                    kubectl apply -f monitoring.yaml
                    kubectl rollout status deployment/prometheus -n monitoring --timeout=300s
                    kubectl rollout status deployment/grafana -n monitoring --timeout=300s
                    kubectl get pods -n monitoring
                    kubectl get svc -n monitoring
                '''
            }
        }
    }
    post {
        success { echo 'Pipeline SUCCESS - Build, Push, Deploy to EKS and Monitoring completed' }
        failure { echo 'Pipeline FAILED - check console output above' }
    }
}
