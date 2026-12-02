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
