#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
prom_query() {
  kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query --data-urlencode "query=$1"
}
query='sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m]))'
for attempt in $(seq 1 24); do
  pod="$(prom_query "topk(1, $query)" | sed -n 's/.*"pod":"\([^"]*\)".*/\1/p')"
  [ -n "$pod" ] && break
  sleep 10
done
kubectl -n starfleet create configmap network-report \
  --from-literal=busiest-receiver-pod="$pod" \
  --from-literal=receive-drop-metric=node_network_receive_drop_total \
  --from-literal=pod-receive-query="$query" \
  --dry-run=client -o yaml | kubectl apply -f -
