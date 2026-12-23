#!/bin/bash
# One-time bootstrap: create the GCS bucket that stores Terraform state (run once, before "terraform init").

set -euo pipefail

PROJECT_ID="${PROJECT_ID:-jenkins-gke-pipeline}"
REGION="${REGION:-europe-central2}"
BUCKET="${BUCKET:-${PROJECT_ID}-tfstate}"

if gcloud storage buckets describe "gs://$BUCKET" --project "$PROJECT_ID" >/dev/null 2>&1; then
    echo "Bucket gs://$BUCKET already exists, skipping creation."
else
    gcloud storage buckets create "gs://$BUCKET" \
        --project "$PROJECT_ID" \
        --location "$REGION" \
        --uniform-bucket-level-access \
        --public-access-prevention
fi

# keep old state versions, so a broken state can be restored
gcloud storage buckets update "gs://$BUCKET" --versioning

echo "Terraform state bucket: gs://$BUCKET"
