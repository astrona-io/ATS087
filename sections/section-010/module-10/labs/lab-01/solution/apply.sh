#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-010-01-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
query='sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet-087-010-01-01"}[2m]))'
pod=""
for attempt in $(seq 1 24); do
  pod="$(kubectl -n starfleet-087-010-01-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-01-01.svc.cluster.local:9090/api/v1/query --data-urlencode "query=topk(1, $query)" | sed -n 's/.*"pod":"\([^"]*\)".*/\1/p')"
  [ -n "$pod" ] && break
  sleep 10
done
kubectl -n starfleet-087-010-01-01 create configmap network-report \
  --from-literal=busiest-receiver-pod="$pod" \
  --from-literal=receive-drop-metric=node_network_receive_drop_total \
  --from-literal=pod-receive-query="$query" \
  --dry-run=client -o yaml | kubectl apply -f -
