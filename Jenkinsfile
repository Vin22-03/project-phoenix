pipeline {
    agent {
        label 'node22'
    }

    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        timeout(time: 60, unit: 'MINUTES')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm

                script {
                    env.TESTED_COMMIT = sh(
                        script: 'git rev-parse HEAD',
                        returnStdout: true
                    ).trim()
                }
            }
        }

        stage('Verify Environment') {
            steps {
                sh 'bash scripts/ci/verify-environment.sh'
            }
        }

        stage('Backend Test') {
            steps {
                dir('app/backend') {
                    sh 'npm ci'
                    sh 'npm test'
                }
            }
        }

        stage('Frontend Build') {
            steps {
                dir('app/frontend') {
                    sh 'npm ci'
                    sh 'npm run build'
                }
            }
        }

        stage('SonarQube Analysis') {
            steps {
                script {
                    def scannerHome = tool 'sonar-scanner'

                    withSonarQubeEnv('Phoenix-SonarQube') {
                        withEnv(["SCANNER_HOME=${scannerHome}"]) {
                            sh '"$SCANNER_HOME/bin/sonar-scanner"'
                        }
                    }
                }
            }
        }

        stage('Trivy Filesystem Scan') {
            steps {
                sh 'bash scripts/ci/trivy-fs-scan.sh'
            }
        }

        stage('Container Publishing') {
            agent {
                label 'image-build'
            }

            environment {
                AWS_REGION = 'ap-southeast-2'
                ECR_REGISTRY = '576359434356.dkr.ecr.ap-southeast-2.amazonaws.com'
                ECR_ROLE_ARN = 'arn:aws:iam::576359434356:role/PhoenixEcrPublishRole'
            }

            stages {
                stage('Docker Build') {
                    steps {
                        deleteDir()
                        checkout scm

                        sh 'git checkout --detach "$TESTED_COMMIT"'

                        script {
                            def shortCommit = sh(
                                script: 'git rev-parse --short=12 HEAD',
                                returnStdout: true
                            ).trim()

                            env.IMAGE_TAG = "${shortCommit}-${env.BUILD_NUMBER}"
                        }

                        sh '''
                            docker build --pull \
                                -f app/backend/Dockerfile.hardened \
                                -t phoenix-backend:$IMAGE_TAG app/backend

                            docker build --pull \
                                -t phoenix-frontend:$IMAGE_TAG app/frontend
                        '''
                    }
                }

                stage('Trivy Image Scan') {
                    steps {
                        sh '''
                            mkdir -p reports
                            failed=0

                            for component in backend frontend; do
                                trivy image \
                                    --image-src docker \
                                    --scanners vuln \
                                    --severity HIGH,CRITICAL \
                                    --exit-code 1 \
                                    --no-progress \
                                    --format table \
                                    --output "reports/$component-scan.txt" \
                                    "phoenix-$component:$IMAGE_TAG" || failed=1

                                if [ -f "reports/$component-scan.txt" ]; then
                                    cat "reports/$component-scan.txt"
                                fi
                            done

                            exit "$failed"
                        '''
                    }
                }

                stage('ECR Push') {
                    steps {
                        withCredentials([[
                            $class: 'AmazonWebServicesCredentialsBinding',
                            credentialsId: 'aws-phoenix-ecr',
                            roleArn: env.ECR_ROLE_ARN
                        ]]) {
                            sh '''#!/bin/bash
set -euo pipefail

aws sts get-caller-identity

export DOCKER_CONFIG=$(mktemp -d)
trap 'rm -rf "$DOCKER_CONFIG"' EXIT

aws ecr get-login-password --region "$AWS_REGION" |
    docker login --username AWS --password-stdin "$ECR_REGISTRY"

for component in backend frontend; do
    docker tag "phoenix-$component:$IMAGE_TAG" \
        "$ECR_REGISTRY/phoenix/$component:$IMAGE_TAG"

    docker push "$ECR_REGISTRY/phoenix/$component:$IMAGE_TAG"
done

docker logout "$ECR_REGISTRY"
'''
                        }
                    }
                }
            }

            post {
                always {
                    archiveArtifacts artifacts: 'reports/*',
                                     allowEmptyArchive: true
                }
            }
        }

        stage('Deploy to EKS') {
            agent {
                label 'terraform'
            }

            environment {
                AWS_REGION = 'ap-southeast-2'
            }

            steps {
                deleteDir()
                checkout scm

                sh 'git checkout --detach "$TESTED_COMMIT"'

                sh 'bash scripts/ci/install-deploy-tools.sh "$WORKSPACE/.deploy-tools"'

                withCredentials([[
                    $class: 'AmazonWebServicesCredentialsBinding',
                    credentialsId: 'aws-phoenix',
                    roleArn: 'arn:aws:iam::576359434356:role/phoenix-eks-deploy'
                ]]) {
                    sh 'bash scripts/ci/deploy-eks.sh'
                }
            }
        }

    }

    post {
        success {
            echo 'PhoenixCart CI/CD pipeline passed'
        }

        failure {
            echo 'PhoenixCart CI pipeline failed'
        }
    }
}

