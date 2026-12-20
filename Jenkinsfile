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
    }
    stage('Push') {
      environment {
        IMAGE = "europe-central2-docker.pkg.dev/jenkins-gke-pipeline/app-images/flask-app:${BUILD_NUMBER}"
      }
      steps {
        sh '''
          curl -s -H "Metadata-Flavor: Google" \
            http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token \
            | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])" \
            | docker login -u oauth2accesstoken --password-stdin https://europe-central2-docker.pkg.dev
          docker tag flask-app:$BUILD_NUMBER $IMAGE
          docker push $IMAGE
        '''
      }
    }
  }
}

