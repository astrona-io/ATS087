#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-01-02}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
# Step 2 of solution.md: add a log block for the denial class right below errors in the Corefile.
corefile="$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}')"
corefile="$(printf '%s\n' "$corefile" | awk '!done && /^[[:space:]]*errors[[:space:]]*$/ { print; indent = $0; sub(/errors.*/, "", indent); print indent "log . {"; print indent "    class denial"; print indent "}"; done = 1; next } { print }')"
kubectl -n kube-system create configmap coredns --from-literal=Corefile="$corefile" --dry-run=client -o yaml | kubectl apply -f -
# Steps 3 and 4: wait until CoreDNS logs the NXDOMAIN answers, then write the report.
fetcher_ip="$(kubectl -n starfleet-087-030-01-02 get pods -l app=fetcher --field-selector=status.phase=Running -o jsonpath='{.items[0].status.podIP}')"
logged=""
for attempt in $(seq 1 30); do
  logged="$(kubectl -n kube-system logs -l k8s-app=kube-dns --tail=2000 --prefix=false | grep NXDOMAIN | grep -F "] $fetcher_ip:" | head -n 1 || true)"
  [ -n "$logged" ] && break
  sleep 10
done
if [ -z "$logged" ]; then
  printf 'No NXDOMAIN answer to fetcher appeared in the CoreDNS logs\n' >&2
  exit 1
fi
kubectl -n starfleet-087-030-01-02 create configmap denial-audit \
  --from-literal=client-ip="$fetcher_ip" \
  --dry-run=client -o yaml | kubectl apply -f -
