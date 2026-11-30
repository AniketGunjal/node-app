pipeline {
    agent any
    options { timestamps(); disableConcurrentBuilds() }
    environment {
        APP_NAME = 'node-app'
        DOCKERHUB_CREDENTIALS = 'dockerhub-creds'
    }
    stages {
        stage('Checkout') {
            steps { checkout scm }
        }
        stage('Install & Test') {
            steps {
                sh 'npm install --no-audit --no-fund'
                sh 'npm test'
            }
        }
        stage('Build Docker Image') {
            steps {
                script {
                    env.IMAGE_TAG = "${env.BUILD_NUMBER}"
                    env.IMAGE_NAME = "${env.DOCKERHUB_USERNAME}/${env.APP_NAME}:${env.IMAGE_TAG}"
                }
                sh 'docker build -t "$IMAGE_NAME" .'
            }
        }
        stage('Push Image') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DH_USER', passwordVariable: 'DH_TOKEN')]) {
                    sh '''
                        echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
                        docker push "$IMAGE_NAME"
                        docker logout
                    '''
                }
            }
        }
        stage('Deploy with Terraform') {
            steps {
                withCredentials([file(credentialsId: 'kubeconfig', variable: 'KUBECONFIG_FILE')]) {
                    sh '''
                        export KUBECONFIG="$KUBECONFIG_FILE"
                        terraform -chdir=terraform init -input=false
                        terraform -chdir=terraform apply -input=false -auto-approve \
                          -var="image=$IMAGE_NAME" \
                          -var="kubeconfig_path=$KUBECONFIG_FILE"
                    '''
                }
            }
        }
        stage('Verify Deployment') {
            steps {
                withCredentials([file(credentialsId: 'kubeconfig', variable: 'KUBECONFIG_FILE')]) {
                    sh '''
                        export KUBECONFIG="$KUBECONFIG_FILE"
                        kubectl rollout status deployment/node-app -n node-app --timeout=120s
                        kubectl get pods,svc -n node-app
                    '''
                }
            }
        }
    }
    post {
        always { archiveArtifacts artifacts: 'terraform/*.tf', allowEmptyArchive: true }
        success { echo 'CI/CD pipeline completed successfully.' }
        failure { echo 'Pipeline failed. Review the stage logs before retrying.' }
    }
}
