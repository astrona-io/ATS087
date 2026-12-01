#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-010-02-02}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
kubectl apply -f "$lab_directory/bootstrap/manifests/start.yaml"
kubectl -n monitoring-087-010-02-02 rollout status deployment/prometheus --timeout=240s
kubectl -n monitoring-087-010-02-02 rollout status daemonset/node-exporter --timeout=240s
kubectl -n starfleet-087-010-02-02 rollout status deployment/files --timeout=240s
kubectl -n starfleet-087-010-02-02 rollout status deployment/fetcher --timeout=240s
kubectl -n starfleet-087-010-02-02 wait --for=condition=Ready pod/shuttle --timeout=180s
