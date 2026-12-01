#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-010-02-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$solution_directory/configmap-prometheus-rules.yaml"
# The kubelet updates the mounted ConfigMap after a short delay; reload until the rule is loaded.
for attempt in $(seq 1 18); do
  sleep 10
  kubectl -n starfleet-087-010-02-01 exec shuttle -- curl -s -X POST http://prometheus.monitoring-087-010-02-01.svc.cluster.local:9090/-/reload || true
  if kubectl -n starfleet-087-010-02-01 exec shuttle -- curl -s http://prometheus.monitoring-087-010-02-01.svc.cluster.local:9090/api/v1/rules | grep -q '"DnsNxdomainResponses"'; then
    break
  fi
done
