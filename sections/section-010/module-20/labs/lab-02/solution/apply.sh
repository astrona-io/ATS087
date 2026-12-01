#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-010-02-02}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$solution_directory/configmap-prometheus-rules.yaml"
# The kubelet updates the mounted ConfigMap after a short delay; reload until the rule is loaded.
for attempt in $(seq 1 18); do
  sleep 10
  kubectl -n starfleet-087-010-02-02 exec shuttle -- curl -s -X POST http://prometheus.monitoring-087-010-02-02.svc.cluster.local:9090/-/reload || true
  if kubectl -n starfleet-087-010-02-02 exec shuttle -- curl -s http://prometheus.monitoring-087-010-02-02.svc.cluster.local:9090/api/v1/rules | grep -q '"pod:network_receive_bytes:rate1m"'; then
    break
  fi
done
pod=""
for attempt in $(seq 1 12); do
  pod="$(kubectl -n starfleet-087-010-02-02 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-02-02.svc.cluster.local:9090/api/v1/query --data-urlencode 'query=topk(1, pod:network_receive_bytes:rate1m)' | sed -n 's/.*"pod":"\([^"]*\)".*/\1/p')"
  [ -n "$pod" ] && break
  sleep 10
done
kubectl -n starfleet-087-010-02-02 create configmap network-baseline \
  --from-literal=busiest-receiver-pod="$pod" \
  --from-literal=node-drop-query='rate(node_network_receive_drop_total[5m])' \
  --dry-run=client -o yaml | kubectl apply -f -
