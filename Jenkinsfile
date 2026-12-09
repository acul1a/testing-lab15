pipeline {
  agent any
  tools { jdk 'jdk21'; maven 'maven' }

  options {
    timeout(time: 30, unit: 'MINUTES')
    buildDiscarder(logRotator(numToKeepStr: '10'))
    timestamps()
    disableConcurrentBuilds()
  }

  triggers {
    pollSCM('H/5 * * * *')
    cron('TZ=Asia/Qyzylorda\nH 23 * * 1-5')
  }

  parameters {
    choice(name: 'SUITE', choices: ['regression', 'smoke', 'full'], description: 'Тест жиынтығы')
    booleanParam(name: 'RUN_UI', defaultValue: false, description: 'UI тесттерін мәжбүрлі қосу')
  }

  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Build') {
      steps { sh 'mvn -B -DskipTests compile' }
    }

    stage('Smoke') {
      steps {
        sh 'mvn -B -Psmoke test'
        junit allowEmptyResults: true, testResults: '**/target/surefire-reports/*.xml'
        script {
          if (currentBuild.result == 'UNSTABLE') {
            error 'Smoke жиынтығы құлады, келесі кезеңдер орындалмайды'
          }
        }
      }
    }

    stage('Regression') {
      when { expression { params.SUITE != 'smoke' } }
      steps { sh 'mvn -B -Pregression verify' }
    }

    stage('Nightly') {
      when {
        anyOf {
          triggeredBy 'TimerTrigger'
          expression { params.RUN_UI }
          expression { params.SUITE == 'full' }
        }
      }
      parallel {
        stage('UI tests') {
          steps { sh 'mvn -B -Pui test' }
        }
        stage('PIT mutation') {
          steps { sh 'mvn -B org.pitest:pitest-maven:mutationCoverage' }
        }
      }
    }
  }

  post {
    always {
      junit allowEmptyResults: true, testResults: '**/target/surefire-reports/*.xml, **/target/failsafe-reports/*.xml'
      recordCoverage tools: [[parser: 'JACOCO', pattern: '**/target/site/jacoco/jacoco.xml']], ignoreParsingErrors: true
      archiveArtifacts artifacts: 'target/pit-reports/**', allowEmptyArchive: true
    }
    regression {
      script { currentBuild.description = 'Регрессия пайда болды' }
    }
    fixed {
      script { currentBuild.description = 'Регрессия жойылды' }
    }
  }
}