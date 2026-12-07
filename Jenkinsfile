pipeline {
    agent any
    environment {
        DOCKER_IMAGE = 'sudha15/trend-app:latest'
        EKS_CLUSTER = 'trend-cluster'
        AWS_REGION = 'ap-south-1'
    }
    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/sudhakar-sundharam/trend-app-project.git'
            }
        }
        stage('Build') {
            steps {
                sh 'docker build -t trend-app:latest .'
            }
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
                    sh 'aws eks update-kubeconfig --name trend-cluster --region ap-south-1'
                    sh 'kubectl apply -f deployment.yaml'
                    sh 'kubectl apply -f service.yaml'
                    sh 'kubectl rollout status deployment/trend-app'
                    sh 'kubectl get pods'
                    sh 'kubectl get svc trend-app-service'
                }
            }
        }
        stage('Monitoring Setup - Prometheus + Grafana') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'aws-creds', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY')]) {
                    sh 'aws eks update-kubeconfig --name trend-cluster --region ap-south-1'
                    sh 'kubectl apply -f monitoring.yaml'
                    sh 'kubectl get pods -n monitoring'
                    sh 'kubectl get svc -n monitoring'
                }
            }
        }
    }
    post {
        success { echo 'Deployment and Monitoring SUCCESS!' }
        failure { echo 'Deployment FAILED - Check SCP / EKS access' }
    }
}
