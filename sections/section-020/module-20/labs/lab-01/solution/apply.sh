#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-020-02-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
ns=starfleet-087-020-02-01
api=http://jaeger.monitoring-087-020-02-01.svc.cluster.local:16686/api/v3
since="$(python3 -c 'import datetime; print((datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(hours=1)).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
until="$(python3 -c 'import datetime; print((datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=1)).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
summary=""
for attempt in $(seq 1 24); do
  if summary="$(kubectl -n "$ns" exec shuttle -- curl -s -G "$api/traces" \
      --data-urlencode query.serviceName=edge \
      --data-urlencode query.durationMin=2900ms \
      --data-urlencode query.startTimeMin="$since" \
      --data-urlencode query.startTimeMax="$until" \
      --data-urlencode query.searchDepth=5 | python3 "$solution_directory/summary.py")"; then
    break
  fi
  sleep 10
done
if [[ -z "$summary" ]]; then
  printf 'Jaeger has no trace of edge longer than 2.9 seconds\n' >&2
  exit 1
fi
value() { printf '%s\n' "$summary" | sed -n "s/^$1=//p"; }
kubectl -n "$ns" create configmap latency-report \
  --from-literal=slow-trace-id="$(value trace-id)" \
  --from-literal=slow-path=/delay/3 \
  --from-literal=slowest-service="$(value longest-service)" \
  --dry-run=client -o yaml | kubectl apply -f -
