#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-020-02-02}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
ns=starfleet-087-020-02-02
kubectl apply -f "$solution_directory/configmap-edge-envoy.yaml"
kubectl -n "$ns" rollout restart deployment/edge
kubectl -n "$ns" rollout status deployment/edge --timeout=240s
kubectl -n "$ns" exec shuttle -- curl -s -o /dev/null "http://edge.$ns.svc.cluster.local:8080/status/200"
