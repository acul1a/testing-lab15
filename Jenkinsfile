pipeline {
  agent any
  tools { jdk 'jdk21'; maven 'maven' }
  options {
    timeout(time: 30, unit: 'MINUTES')
    buildDiscarder(logRotator(numToKeepStr: '10'))
    timestamps()
    disableConcurrentBuilds()
  }
  stages {
    stage('Checkout') { steps { checkout scm } }
    stage('Build')    { steps { sh 'mvn -B -DskipTests compile' } }
    stage('Smoke')    { steps { sh 'mvn -B -Psmoke test' } }
  }
  post {
    always { junit allowEmptyResults: true, testResults: '**/target/surefire-reports/*.xml' }
  }
}
