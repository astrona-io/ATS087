#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-020-04-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
ns=starfleet-087-020-04-01
api=http://jaeger.monitoring-087-020-04-01.svc.cluster.local:16686/api/v3
kubectl -n "$ns" exec shuttle -- curl -s -o /dev/null \
  -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' \
  "http://edge.$ns.svc.cluster.local:8080/status/200"
kubectl -n "$ns" create configmap propagation-report \
  --from-literal=trace-id=5b8aa5a2d2c872e8321cf37308d69df2 \
  --from-literal=client-parent-span-id=051581bf3cb55c13 \
  --from-literal=trace-flags=01 \
  --dry-run=client -o yaml | kubectl apply -f -
