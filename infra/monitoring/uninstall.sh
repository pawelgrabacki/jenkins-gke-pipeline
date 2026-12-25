#!/usr/bin/env bash
# Removes kube-prometheus-stack and the "monitoring" namespace.
# Run it before destroying the cluster.
# Usage: ./infra/monitoring/uninstall.sh
set -euo pipefail

helm uninstall monitoring -n monitoring --ignore-not-found --wait

kubectl delete namespace monitoring --ignore-not-found
