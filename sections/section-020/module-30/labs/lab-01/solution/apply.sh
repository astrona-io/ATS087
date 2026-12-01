#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-020-03-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$solution_directory/configmap-jaeger-config.yaml"
kubectl -n monitoring-087-020-03-01 rollout restart deployment/jaeger
kubectl -n monitoring-087-020-03-01 rollout status deployment/jaeger --timeout=240s
