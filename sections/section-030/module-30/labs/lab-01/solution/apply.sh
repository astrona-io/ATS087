#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
uid="$(kubectl -n starfleet get pod -l app=edge -o jsonpath='{.items[0].metadata.uid}')"
for attempt in $(seq 1 12); do
  count="$(kubectl -n starfleet logs deployment/edge --tail=2000 | grep -c '" 403 ' || true)"
  [ "${count:-0}" -ge 1 ] && break
  sleep 10
done
kubectl -n starfleet create configmap log-report \
  --from-literal=log-directory=/var/log/pods \
  --from-literal=edge-pod-uid="$uid" \
  --from-literal=denied-count="$count" \
  --dry-run=client -o yaml | kubectl apply -f -
