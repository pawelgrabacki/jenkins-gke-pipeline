import os
from flask import Flask

app = Flask(__name__)


@app.route("/")
def hello():
    build_number = os.getenv("BUILD_NUMBER", "unknown")

    return f"""
    <html>
        <head><title>python-demo-app</title></head>
        <body>
            <h1>Hello from Flask</h1>

            <h3>
              Hello World from GCP GKE with Docker Image containing simple Python/Flask app that was created form Github Repo.
              <br>
              Paweł Grabacki - 64287!!!!!
            </h3>

            <p><b>Jenkins Build Number:</b> {build_number}</p>

            <p>This is HTML returned directly from main.py</p>

            <ul>
              <li><a href="https://github.com/pawelgrabacki/jenkins-gke-pipeline">
                github.com/pawelgrabacki/jenkins-gke-pipeline
              </a></li>

              <li><a href="https://hub.docker.com/repository/docker/pawelgrabacki/jenkins-gke-pipeline">
                /dockerhub/pawelgrabacki/jenkins-gke-pipeline
              </a></li>
            </ul>

            <p>Update #1</p>
            <p>Update #2</p>
        </body>
    </html>
    """


@app.route("/health")
def health():
    return "ok", 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
