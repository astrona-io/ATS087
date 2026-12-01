#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' http://edge.starfleet.svc.cluster.local:8080/status/200
kubectl -n starfleet create configmap propagation-report \
  --from-literal=trace-id=5b8aa5a2d2c872e8321cf37308d69df2 \
  --from-literal=client-parent-span-id=051581bf3cb55c13 \
  --from-literal=trace-flags=01 \
  --dry-run=client -o yaml | kubectl apply -f -
sleep 15
