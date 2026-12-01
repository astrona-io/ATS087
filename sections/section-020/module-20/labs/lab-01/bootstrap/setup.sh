#!/usr/bin/env bash
# Creates the example workloads in the kind cluster and waits until they are ready.
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-020-02-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
kubectl apply -f "$lab_directory/bootstrap/manifests/start.yaml"
kubectl -n monitoring-087-020-02-01 rollout status deployment/jaeger --timeout=240s
kubectl -n starfleet-087-020-02-01 rollout status deployment/probe --timeout=240s
kubectl -n starfleet-087-020-02-01 rollout status deployment/backend-proxy --timeout=240s
kubectl -n starfleet-087-020-02-01 rollout status deployment/edge --timeout=240s
kubectl -n starfleet-087-020-02-01 rollout status deployment/caller --timeout=240s
kubectl -n starfleet-087-020-02-01 wait --for=condition=Ready pod/shuttle --timeout=180s
