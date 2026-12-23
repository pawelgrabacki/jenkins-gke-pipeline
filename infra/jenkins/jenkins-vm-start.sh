#!/bin/bash
# Start the stopped Jenkins VM. The Jenkins container starts by itself (--restart unless-stopped).
# Jenkins UI: gcloud compute start-iap-tunnel jenkins-vm 8080 --local-host-port=localhost:8080 --zone europe-central2-a
set -euo pipefail

PROJECT_ID="${PROJECT_ID:-jenkins-gke-pipeline}"
ZONE="${ZONE:-europe-central2-a}"
VM_NAME="${VM_NAME:-jenkins-vm}"

gcloud compute instances start "$VM_NAME" --zone "$ZONE" --project "$PROJECT_ID"

gcloud compute instances describe "$VM_NAME" --zone "$ZONE" --project "$PROJECT_ID" \
    --format='value(name,status)'
