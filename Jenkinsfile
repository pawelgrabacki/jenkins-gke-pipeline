// minimal CI pipeline: install dependencies, lint, test.
// jenkins  checks GitHub for new commits every ~2 minutes (it has no public address, so no webhook).

pipeline {
  agent any

  triggers {
    pollSCM('H/2 * * * *')
  }

  stages {
    stage('Setup') {
      steps {
        sh '''
          python3 -m venv .venv
          .venv/bin/pip install --quiet -r requirements.txt
        '''
      }
    }

   stage('Lint') {
      steps {
        sh '.venv/bin/python -m flake8 app tests'
      }
    }  

   stage('Test') {
      steps {
        sh '.venv/bin/python -m pytest -v'
      }
    }

    stage('Build') {
      steps {
        sh 'docker build -t flask-app:$BUILD_NUMBER .'
      }
      
    stage('Push') {
      steps {
        sh 'docker build -t flask-app:$BUILD_NUMBER .'
      }
    }
  }
}

