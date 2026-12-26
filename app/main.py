import os
from flask import Flask

app = Flask(__name__)


@app.route("/")
def hello():
    build_number = os.getenv("BUILD_NUMBER", "unknown")

    return f"""
    <html>
        <head><title>jenkins-gke-pipeline</title></head>
        <body>
            <h1>Hello from Flask</h1>

            <h3>
              Hello World from GCP GKE with Docker Image containing simple
              Python/Flask app that was created form Github Repo.
              <br>
              Paweł Grabacki
            </h3>

            <p><b>Jenkins Build Number:</b> {build_number}</p>

            <p>This is HTML returned directly from main.py</p>

            <ul>
              <li><a href="https://github.com/pawelgrabacki/jenkins-gke-pipeline">
                github.com/pawelgrabacki/jenkins-gke-pipeline
              </a></li>
            </ul>

            <p>Update #1 test</p>
            <p>Update #2 on dev 20.12.2026 16:51 merged via PR</p>
            <p>Update #3 on dev 20.12.2026 17:09 merged via PR</p>
            <p>Update #4 on dev 20.12.2026 17:15 merged via PR</p>
            <p>Update #5 on dev 20.12.2026 17:27 merged via PR</p>
            <p>Update #6 on dev 25.12.2026 17:45 merged to main</p>
            <p>Update #7 on main 25.12.2026 17:53</p>
            <p>Update #8 on main 25.12.2026 18:01</p>
            <p>Update #9 on main 25.12.2026 18:06</p>
            <p>Update #10 on main 25.12.2026 18:16</p>
            <p>Update #11 on main 25.12.2026 18:30 k8s (got monitoring working prometheus and grfana HELM)</p>
            <p>Update #12 on main 25.12.2026 19:10 k8s deployment build number is working + migrated to  gunicorn </p>
            <p>Update #13 on main 26.12.2026 17:04 deployed using helm chart</p>
            <p>Update #13 on main 26.12.2026 17:04 deployed using helm chart + got moinitoring working</p>
        </body>
    </html>
    """


@app.route("/health")
def health():
    return "ok", 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)
