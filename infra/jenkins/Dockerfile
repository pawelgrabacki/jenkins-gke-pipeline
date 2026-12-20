# Jenkins controller with a simple base configuration.
# Plugins are installed from the web UI (setup wizard / Manage Jenkins -> Plugins).
#
# Build:
#   docker build -t jenkins infra/jenkins


FROM jenkins/jenkins:lts-jdk21

# Python for lint + tests, docker-cli for the Build stage (uses the VM's Docker via the mounted socket)
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv docker-cli \
    && rm -rf /var/lib/apt/lists/*
USER jenkins

EXPOSE 8080 50000
