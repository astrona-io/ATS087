#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-010-03-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
count=""
for attempt in $(seq 1 12); do
  count="$(kubectl -n starfleet-087-010-03-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-03-01.svc.cluster.local:9090/api/v1/query --data-urlencode 'query=count(up == 1)' | sed -n 's/.*"value":\[[^,]*,"\([0-9]*\)".*/\1/p')"
  [ -n "$count" ] && break
  sleep 10
done
kubectl -n starfleet-087-010-03-01 create configmap saturation-report \
  --from-literal=conntrack-limit-metric=node_nf_conntrack_entries_limit \
  --from-literal=retransmission-query='rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])' \
  --from-literal=targets-up="$count" \
  --dry-run=client -o yaml | kubectl apply -f -
