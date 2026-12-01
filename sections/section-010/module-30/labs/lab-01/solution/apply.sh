#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-010-03-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
api=http://prometheus.monitoring-087-010-03-01.svc.cluster.local:9090/api/v1
# Wait until Prometheus has scraped every active target and all of them are
# up, and the count is the same on two reads in a row: right after the start,
# some targets are not discovered or not scraped yet.
count=""
previous=""
for attempt in $(seq 1 24); do
  current="$(kubectl -n starfleet-087-010-03-01 exec shuttle -- curl -s "$api/targets?state=active" \
    | python3 -c 'import json, sys; targets = json.load(sys.stdin)["data"]["activeTargets"]; print(len(targets) if targets and all(t["health"] == "up" for t in targets) else "")' || true)"
  if [ -n "$current" ] && [ "$current" = "$previous" ]; then
    count="$(kubectl -n starfleet-087-010-03-01 exec shuttle -- curl -s -G "$api/query" --data-urlencode 'query=count(up == 1)' \
      | python3 -c 'import json, sys; result = json.load(sys.stdin)["data"]["result"]; print(result[0]["value"][1] if result else "")' || true)"
    [ "$count" = "$current" ] && break
  fi
  previous="$current"
  sleep 10
done
if [ -z "$count" ]; then
  printf 'Prometheus did not report every target up\n' >&2
  exit 1
fi
kubectl -n starfleet-087-010-03-01 create configmap saturation-report \
  --from-literal=conntrack-limit-metric=node_nf_conntrack_entries_limit \
  --from-literal=retransmission-query='rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])' \
  --from-literal=targets-up="$count" \
  --dry-run=client -o yaml | kubectl apply -f -
