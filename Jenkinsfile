
pipeline {
    agent any

    environment {
        AWS_REGION  = 'ap-south-1'
        EKS_CLUSTER = 'apple-website-eks'
        ECR_REPO    = 'apple-website'
        K8S_NS      = 'apple-website'
        PATH = "/usr/local/bin:/usr/bin:/bin:${env.PATH}"
        PATH = "/usr/local/bin:/usr/bin:/bin:${env.PATH}"
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/Akshat250324/Apple-Website-DevOps.git'
            }
        }

        stage('SonarQube Analysis') {
    steps {
        withSonarQubeEnv('SonarQube') {
            script {
                def scannerHome = tool 'SonarQube-Scanner'

                sh """
                    ${scannerHome}/bin/sonar-scanner \
                      -Dsonar.projectKey=apple-website-ci-cd \
                      -Dsonar.sources=.
                """
            }
        }
    }
}
        stage('Docker Build') {
            steps {
                sh '''
                    docker build \
                      -t apple-website:${BUILD_NUMBER} .
                '''
            }
        }

        stage('Django Test') {
            steps {
                sh '''
                    docker run --rm \
                      -e DJANGO_SECRET_KEY=ci-test-only \
                      -e DEBUG=False \
                      -e ALLOWED_HOSTS=localhost \
                      apple-website:${BUILD_NUMBER} \
                      python manage.py check
                '''
            }
        }

        stage('Push to ECR') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key-id',
                           variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-access-key',
                           variable: 'AWS_SECRET_ACCESS_KEY')
                ]) {
                    sh '''
                        set -e

                        ACCOUNT_ID=$(aws sts get-caller-identity \
                          --query Account --output text)

                        ECR_URI="${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPO}"

                        aws ecr get-login-password --region "$AWS_REGION" |
                          docker login --username AWS --password-stdin \
                          "${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

                        docker tag apple-website:${BUILD_NUMBER} \
                          "${ECR_URI}:${BUILD_NUMBER}"

                        docker push "${ECR_URI}:${BUILD_NUMBER}"

                        echo "IMAGE_URI=${ECR_URI}:${BUILD_NUMBER}" \
                          > image.env
                    '''
                }
            }
        }

        stage('Configure EKS') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key-id',
                           variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-access-key',
                           variable: 'AWS_SECRET_ACCESS_KEY')
                ]) {
                    sh '''
                        aws eks update-kubeconfig \
                          --region "$AWS_REGION" \
                          --name "$EKS_CLUSTER"

                        kubectl get nodes
                    '''
                }
            }
        }

        stage('Deploy to EKS') {
            steps {
                script {
                    def imageUri = sh(
                        script: "cat image.env | cut -d= -f2",
                        returnStdout: true
                    ).trim()

                    withCredentials([
                        string(credentialsId: 'aws-access-key-id',
                               variable: 'AWS_ACCESS_KEY_ID'),
                        string(credentialsId: 'aws-secret-access-key',
                               variable: 'AWS_SECRET_ACCESS_KEY')
                    ]) {
                        sh """
                            kubectl apply -f k8s/namespace.yaml
                            kubectl apply -f k8s/configmap.yaml
                            kubectl apply -f k8s/secret.yaml
                            kubectl apply -f k8s/service.yaml
                            kubectl apply -f k8s/deployment.yaml

                            kubectl set image deployment/apple-website \
                              apple-website=${imageUri} \
                              -n ${K8S_NS}

                            kubectl rollout status deployment/apple-website \
                              -n ${K8S_NS} --timeout=300s
                        """
                    }
                }
            }
        }
    }

    post {
        success {
            echo 'Apple Website CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'Pipeline failed. Check the stage logs.'
        }
    }
}
