#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
prom_query() {
  kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query --data-urlencode "query=$1"
}
for attempt in $(seq 1 12); do
  count="$(prom_query 'count(up == 1)' | sed -n 's/.*"value":\[[^,]*,"\([0-9]*\)".*/\1/p')"
  [ -n "$count" ] && break
  sleep 10
done
kubectl -n starfleet create configmap saturation-report \
  --from-literal=conntrack-limit-metric=node_nf_conntrack_entries_limit \
  --from-literal=retransmission-query='rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])' \
  --from-literal=targets-up="$count" \
  --dry-run=client -o yaml | kubectl apply -f -
