pipeline {
    agent {
        label 'node22'
    }

    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        timeout(time: 15, unit: 'MINUTES')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify Environment') {
            steps {
                sh '''
                    hostname
                    whoami
                    node --version
                    npm --version
                    git --version
                '''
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
    }

    post {
        success {
            echo 'PhoenixCart CI pipeline passed'
        }
        failure {
            echo 'PhoenixCart CI pipeline failed'
        }
    }
}
