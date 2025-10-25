pipeline {
    agent any
    environment {
        BACKEND_ECR = 'public.ecr.aws/p0c5u5r0/dev-backend-repo' 
        FRONTEND_ECR  = 'public.ecr.aws/p0c5u5r0/dev-frontend-repo' 
        DISCORD_WEBHOOK = credentials('DISCORD_WEBHOOK')
    }
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        stage('Build Frontend Docker Image') {
            steps {
                dir('frontend') {
                    script {
                        dockerImageFrontend = docker.build("$FRONTEND_ECR:latest")
                    }
                }
            }
        }
        stage('Build Backend Docker Image') {
            steps {
                dir('backend') {
                    script {
                        dockerImageBackend = docker.build("$BACKEND_ECR:latest")
                    }
                }
            }
        }
        stage('Login to Public ECR') {
            steps {
                script {
                    sh 'aws ecr-public get-login-password --region us-east-1 | docker login --username AWS --password-stdin public.ecr.aws'
                }
            }
        }
        stage('Push Frontend Docker Image') {
            steps {
                script {
                    dockerImageFrontend.push()
                }
            }
        }
        stage('Push Backend Docker Image') {
            steps {
                script {
                    dockerImageBackend.push()
                }
            }
        }
        stage('Restart Kubernetes Deployments') {
            steps {
                script {
                    sh 'kubectl rollout restart deployment/frontend -n ecommerce' 
                    sh 'kubectl rollout restart deployment/backend -n ecommerce'
                }
            }
        }
    }
    post {
        success {
            sh ''' curl -H "Content-Type: application/json" -X POST -d '{"content":"✅ SUCCESS: Job *${env.JOB_NAME}* #${env.BUILD_NUMBER} - <${env.BUILD_URL}|View Build>"}' $DISCORD_WEBHOOK '''
        }
        failure {
            sh ''' curl -H "Content-Type: application/json" -X POST -d '{"content":"❌ FAILURE: Job *${env.JOB_NAME}* #${env.BUILD_NUMBER} - <${env.BUILD_URL}|View Build>"}' $DISCORD_WEBHOOK '''   
        }
        unstable {
            sh ''' curl -H "Content-Type: application/json" -X POST -d '{"content":"⚠️ UNSTABLE: Job *${env.JOB_NAME}* #${env.BUILD_NUMBER} - <${env.BUILD_URL}|View Build>"}' $DISCORD_WEBHOOK '''   
        }
        aborted {
            sh ''' curl -H "Content-Type: application/json" -X POST -d '{"content":"⏸️ ABORTED: Job *${env.JOB_NAME}* #${env.BUILD_NUMBER} - <${env.BUILD_URL}|View Build>"}' $DISCORD_WEBHOOK ''' 
        }
        always {
            cleanWs()
        }
    }   
}



