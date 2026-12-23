#!/bin/bash
# Stop the Jenkins VM to save compute cost when it's not in use.
# The disk is kept, so Jenkins data and jobs survive. Start it again with jenkins-vm-start.sh.
set -euo pipefail

PROJECT_ID="${PROJECT_ID:-jenkins-gke-pipeline}"
ZONE="${ZONE:-europe-central2-a}"
VM_NAME="${VM_NAME:-jenkins-vm}"

gcloud compute instances stop "$VM_NAME" --zone "$ZONE" --project "$PROJECT_ID"

gcloud compute instances describe "$VM_NAME" --zone "$ZONE" --project "$PROJECT_ID" \
    --format='value(name,status)'
