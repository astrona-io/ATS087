#!/usr/bin/env bash
# Creates the example workloads in the kind cluster and waits until they are ready.
set -euo pipefail
if [[ "$(kubectl config current-context)" != "kind-astro-ats-087-playground-010-03" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
bootstrap_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$bootstrap_directory/manifests/start.yaml"
kubectl -n monitoring rollout status deployment/prometheus --timeout=240s
  kubectl -n monitoring rollout status daemonset/node-exporter --timeout=240s
  kubectl -n starfleet rollout status deployment/files --timeout=240s
  kubectl -n starfleet rollout status deployment/fetcher --timeout=240s
  kubectl -n starfleet wait --for=condition=Ready pod/shuttle --timeout=180s
