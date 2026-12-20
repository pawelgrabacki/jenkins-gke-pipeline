# Jenkins controller with a simple base configuration.
# Plugins are installed from the web UI (setup wizard / Manage Jenkins -> Plugins).

# Build:
#   docker build -t jenkins infra/jenkins


FROM jenkins/jenkins:lts-jdk21

# Python for lint + tests, docker-cli for the Build stage (uses the VM's Docker via the mounted socket)
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-venv docker-cli curl gnupg ca-certificates \
    && curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
       | gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
       > /etc/apt/sources.list.d/google-cloud-sdk.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends google-cloud-cli kubectl google-cloud-cli-gke-gcloud-auth-plugin \
    && rm -rf /var/lib/apt/lists/*
USER jenkins

EXPOSE 8080 50000
