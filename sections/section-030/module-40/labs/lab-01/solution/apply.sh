#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
kubectl -n outpost exec drifter -- curl -s -o /dev/null -H 'x-request-id: audit-ats087-0001' http://edge.starfleet.svc.cluster.local:8080/admin
sleep 5
kubectl -n starfleet create configmap audit-record \
  --from-literal=request-id=audit-ats087-0001 \
  --from-literal=request-path=/admin \
  --from-literal=response-code=403 \
  --dry-run=client -o yaml | kubectl apply -f -
