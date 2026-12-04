stage('Deploy to EKS') {
    steps {
        withCredentials([usernamePassword(credentialsId: 'aws-creds', usernameVariable: 'AWS_ACCESS_KEY_ID', passwordVariable: 'AWS_SECRET_ACCESS_KEY')]) {
            sh '''
            aws eks update-kubeconfig --name trend-cluster --region ap-south-1
            kubectl apply -f deployment.yaml
            kubectl apply -f service.yaml
            '''
        }
    }
}
