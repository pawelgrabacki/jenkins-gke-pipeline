#!/bin/bash
set -euo pipefail

PROJECT_ID="jenkins-gke-pipeline"
ZONE="${ZONE:-europe-central2-a}"
VM_NAME="${VM_NAME:-demo-vm}"
MACHINE_TYPE="${MACHINE_TYPE:-e2-small}"

#gcloud variables setup. 




#creating e2 instance

gcloud compute instance create "$VM_NAME"\
    --project "$PROJECT_ID"\
    --zone "$ZONE"\
    --machine-type "$VM_NAME"\
    --image-family debian-12 \
    --image-project debian-cloud \
    --boot-disk-size 20GB

gcloud compute instances describe "$VM_NAME" --zone "$ZONE" --project "$PROJECT_ID" \
  --format='get(networkInterfaces[0].accessConfigs[0].natIP)'