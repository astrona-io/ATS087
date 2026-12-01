#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-03-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
namespace=starfleet-087-030-03-01
pod="$(kubectl -n "$namespace" get pods -l app=edge -o jsonpath='{.items[0].metadata.name}')"
uid="$(kubectl -n "$namespace" get pod "$pod" -o jsonpath='{.metadata.uid}')"
count=0
for attempt in $(seq 1 12); do
  count="$(kubectl -n "$namespace" logs "pod/$pod" -c envoy | grep -c '" 403 ' || true)"
  [ "${count:-0}" -ge 1 ] && break
  sleep 10
done
kubectl -n "$namespace" create configmap log-report \
  --from-literal=log-directory="/var/log/pods/${namespace}_${pod}_${uid}" \
  --from-literal=edge-pod-uid="$uid" \
  --from-literal=denied-count="$count" \
  --dry-run=client -o yaml | kubectl apply -f -
