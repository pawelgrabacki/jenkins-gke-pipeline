# Jenkins controller with a simple base configuration.
# Plugins are installed from the web UI (setup wizard / Manage Jenkins -> Plugins).
#
# Build:
#   docker build -t jenkins infra/jenkins
#
# Run:
#   docker run -d --name jenkins --restart unless-stopped \
#     -p 8080:8080 -p 50000:50000 \
#     -v jenkins_home:/var/jenkins_home \
#     jenkins
#
# Initial admin password (for the setup wizard at http://<host>:8080):
#   docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword

FROM jenkins/jenkins:lts-jdk21



EXPOSE 8080 50000
