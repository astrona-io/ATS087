#!/usr/bin/env bash
# Creates the example workloads in the kind cluster and waits until they are ready.
set -euo pipefail
if [[ "$(kubectl config current-context)" != "kind-astro-ats-087-playground-030-01" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
bootstrap_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$bootstrap_directory/manifests/start.yaml"
kubectl -n starfleet rollout status deployment/probe --timeout=240s
  kubectl -n starfleet rollout status deployment/edge --timeout=240s
  kubectl -n starfleet rollout status deployment/fetcher --timeout=240s
  kubectl -n outpost wait --for=condition=Ready pod/drifter --timeout=180s
