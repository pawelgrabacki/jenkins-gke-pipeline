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

FROM jenkins/jenkins:lts-jdk21

# Python for pipeline stages (lint + tests run in a virtualenv)
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv \
    && rm -rf /var/lib/apt/lists/*
USER jenkins

EXPOSE 8080 50000
