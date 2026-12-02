#!/bin/bash
set -suo pipefail

PROJECT_ID="jenkins-gke-pipeline"
ZONE="${ZONE:-europe-central2-a}"
VM_NAME="${VM_NAME:-demo-vm}"
MACHINE_TYPE="${MACHINE_TYPE:-e2-small}"

#gcloud variables setup