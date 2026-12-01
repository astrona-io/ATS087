#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-020-01-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
ns=starfleet-087-020-01-01
trace_id=4bf92f3577b34da6a3ce929d0e0e4736
api=http://jaeger.monitoring-087-020-01-01.svc.cluster.local:16686/api/v3
kubectl -n "$ns" exec shuttle -- curl -s -o /dev/null -H "traceparent: 00-$trace_id-00f067aa0ba902b7-01" "http://edge.$ns.svc.cluster.local:8080/delay/1"
summary=""
for attempt in $(seq 1 24); do
  sleep 5
  if summary="$(kubectl -n "$ns" exec shuttle -- curl -s "$api/traces/$trace_id" | python3 "$solution_directory/summary.py")"; then
    break
  fi
done
if [[ -z "$summary" ]]; then
  printf 'Jaeger did not show the trace %s\n' "$trace_id" >&2
  exit 1
fi
value() { printf '%s\n' "$summary" | sed -n "s/^$1=//p"; }
kubectl -n "$ns" create configmap trace-report \
  --from-literal=services="$(value services)" \
  --from-literal=span-count="$(value span-count)" \
  --from-literal=longest-service="$(value longest-service)" \
  --dry-run=client -o yaml | kubectl apply -f -
