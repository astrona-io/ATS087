#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-01-02}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
kubectl apply -f "$lab_directory/bootstrap/manifests/start.yaml"
kubectl -n starfleet-087-030-01-02 rollout status deployment/probe --timeout=240s
kubectl -n starfleet-087-030-01-02 rollout status deployment/edge --timeout=240s
kubectl -n starfleet-087-030-01-02 rollout status deployment/fetcher --timeout=240s
kubectl -n outpost-087-030-01-02 wait --for=condition=Ready pod/drifter --timeout=180s
