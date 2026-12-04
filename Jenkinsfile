pipeline {
    agent any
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
                sh 'docker tag trend-app:latest sudhakar/trend-app:latest'
                sh 'docker push sudhakar/trend-app:latest'
            }
        }
        stage('Deploy to EKS') {
            steps {
                sh 'aws eks update-kubeconfig --name trend-cluster --region ap-south-1'
                sh 'kubectl apply -f deployment.yaml'
                sh 'kubectl apply -f service.yaml'
                sh 'kubectl get pods'
                sh 'kubectl get svc'
            }
        }
    }
}
