#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-04-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
kubectl -n outpost-087-030-04-01 exec drifter -- curl -s -o /dev/null -H 'x-request-id: audit-ats087-0001' http://edge.starfleet-087-030-04-01.svc.cluster.local:8080/admin
line=""
for attempt in $(seq 1 12); do
  line="$(kubectl -n starfleet-087-030-04-01 logs deployment/edge | grep -F '"audit-ats087-0001"' | tail -n 1 || true)"
  [ -n "$line" ] && break
  sleep 5
done
if [ -z "$line" ]; then
  printf 'The edge log shows no line with the request ID\n' >&2
  exit 1
fi
path="$(printf '%s\n' "$line" | awk -F'"' '{print $2}' | awk '{print $2}')"
code="$(printf '%s\n' "$line" | awk -F'"' '{print $3}' | awk '{print $1}')"
kubectl -n starfleet-087-030-04-01 create configmap audit-record \
  --from-literal=request-id=audit-ats087-0001 \
  --from-literal=request-path="$path" \
  --from-literal=response-code="$code" \
  --dry-run=client -o yaml | kubectl apply -f -
