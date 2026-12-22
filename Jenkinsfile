pipeline {
    agent any

    tools {
        jdk 'java17'
        maven 'maven3'
    }

    environment {
        DOCKER_USERNAME = 'pradeepnayakaby'
        IMAGE_NAME = 'cloudcart-java'
        DOCKER_TAG = 'v1'
        CONTAINER_NAME = 'cloudcart-app'
        HOST_PORT = '5000'
        CONTAINER_PORT = '8080'
    }

    stages {

        stage("Git Checkout") {
            steps {
                git branch: 'main',
                    url: 'https://github.com/microdegree-scrum/CloudCart-Level-1-Java.git'
            }
        }

        stage("Maven Build") {
            steps {
                sh 'mvn clean package'
            }
        }

        stage("Docker Image Build") {
            steps {
                sh 'docker build -t ${DOCKER_USERNAME}/${IMAGE_NAME}:${DOCKER_TAG} .'
            }
        }

        stage("Login into Docker Hub") {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )
                ]) {
                    sh 'echo "$DOCKER_PASSWORD" | docker login -u "$DOCKER_USER" --password-stdin'
                }
            }
        }

        stage("Push Docker Image") {
            steps {
                sh 'docker push ${DOCKER_USERNAME}/${IMAGE_NAME}:${DOCKER_TAG}'
            }
        }

        stage("Docker Image Run") {
            steps {
                sh '''
                    docker rm -f ${CONTAINER_NAME} || true

                    docker run -d -p ${HOST_PORT}:${CONTAINER_PORT} --name ${CONTAINER_NAME} ${DOCKER_USERNAME}/${IMAGE_NAME}:${DOCKER_TAG}
                '''
            }
        }

        stage('Application Test') {
            steps {
                script {
                    def healthy = false

                    for (int i = 1; i <= 30; i++) {

                        echo "Health check attempt: ${i}"

                        def response = sh(
                            script: 'curl -s -o /dev/null -w "%{http_code}" http://localhost:${HOST_PORT}/health || true',
                            returnStdout: true
                        ).trim()

                        if (response == '200') {
                            echo "Application is healthy!"
                            healthy = true
                            break
                        }

                        echo "Application not ready. Waiting 2 seconds..."
                        sleep(time: 2, unit: 'SECONDS')
                    }

                    if (!healthy) {
                        sh 'docker logs ${CONTAINER_NAME} || true'
                        error("Application health check failed!")
                    }
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
        }

        success {
            echo 'Application deployed successfully!'
        }

        failure {
            echo 'Pipeline failed. Please check the Jenkins console output.'
        }
    }
}