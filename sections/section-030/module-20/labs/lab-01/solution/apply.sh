#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-02-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$solution_directory/configmap-edge-envoy.yaml"
kubectl -n starfleet-087-030-02-01 rollout restart deployment/edge
kubectl -n starfleet-087-030-02-01 rollout status deployment/edge --timeout=180s
drifter_ip="$(kubectl -n outpost-087-030-02-01 get pod drifter -o jsonpath='{.status.podIP}')"
kubectl -n starfleet-087-030-02-01 create configmap access-audit \
  --from-literal=denied-client-ip="$drifter_ip" \
  --from-literal=denied-path=/admin \
  --from-literal=denied-status=403 \
  --dry-run=client -o yaml | kubectl apply -f -
