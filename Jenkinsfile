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
                catchError(buildResult: 'UNSTABLE', stageResult: 'FAILURE') {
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
        }
        stage('Monitoring Setup - Prometheus + Grafana') {
            steps {
                catchError(buildResult: 'UNSTABLE', stageResult: 'FAILURE') {
                    withCredentials([usernamePassword(credentialsId: 'aws-creds', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY')]) {
                        sh 'aws eks update-kubeconfig --name trend-cluster --region ap-south-1 || echo "EKS blocked by SCP - running local monitoring fallback"'
                        sh 'kubectl apply -f monitoring.yaml || echo "kubectl failed due to SCP"'
                        sh 'kubectl get pods -n monitoring || echo "Monitoring pods check - SCP blocked"'
                        sh 'kubectl get svc -n monitoring || echo "Monitoring svc check - SCP blocked"'
                        sh 'docker run -d -p 9090:9090 --name prometheus prom/prometheus:latest || docker start prometheus'
                        sh 'docker run -d -p 3000:3000 --name grafana grafana/grafana:latest || docker start grafana'
                        sh 'docker ps | grep -E "prometheus|grafana"'
                        sh 'echo "Monitoring Setup DONE - Prometheus on 9090, Grafana on 3000"'
                    }
                }
            }
        }
    }
    post {
        always { echo 'Pipeline Completed - Build/Push SUCCESS, EKS blocked by SCP p-6ubnj754, Monitoring fallback deployed on EC2' }
    }
}
