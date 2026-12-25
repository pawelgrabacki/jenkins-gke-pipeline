#!/usr/bin/env bash
# Installs or updates kube-prometheus-stack (Prometheus, Grafana, Alertmanager)
# in the "monitoring" namespace.
# Usage: ./infra/monitoring/install.sh
set -euo pipefail

CHART_VERSION="96.9.5"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --version "${CHART_VERSION}" \
  -f "${SCRIPT_DIR}/kube-prometheus-stack/values.yaml" \
  -n monitoring --create-namespace \
  --wait --timeout 10m