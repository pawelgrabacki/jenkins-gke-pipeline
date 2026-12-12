#!/bin/bash
set -euo pipefail

PROJECT_ID="${PROJECT_ID:-jenkins-gke-pipeline}"
ZONE="${ZONE:-europe-central2-a}"
VM_NAME="${VM_NAME:-jenkins-vm}"
MACHINE_TYPE="${MACHINE_TYPE:-e2-small}"
NETWORK="${NETWORK:-jenkins-gke-vpc}"
SUBNET="${SUBNET:-jenkins-gke-vpc-subnet}"

# creating e2 instance (skip if it already exists)

if gcloud compute instances describe "$VM_NAME" --zone "$ZONE" --project "$PROJECT_ID" >/dev/null 2>&1; then
    echo "VM '$VM_NAME' already exists in $ZONE, skipping creation."
else
    gcloud compute instances create "$VM_NAME" \
        --project "$PROJECT_ID" \
        --zone "$ZONE" \
        --machine-type "$MACHINE_TYPE" \
        --network "$NETWORK" \
        --subnet "$SUBNET" \
        --tags jenkins \
        --image-family debian-12 \
        --image-project debian-cloud \
        --boot-disk-size 20GB
fi

# print external IP
gcloud compute instances describe "$VM_NAME" --zone "$ZONE" --project "$PROJECT_ID" \
    --format='get(networkInterfaces[0].accessConfigs[0].natIP)'
