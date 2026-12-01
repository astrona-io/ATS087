#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-01-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
# Step 2 of solution.md: add a log line right below errors in the Corefile.
corefile="$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}')"
if ! printf '%s\n' "$corefile" | grep -Eq '^[[:space:]]*log([[:space:]]|$)'; then
  corefile="$(printf '%s\n' "$corefile" | awk '!done && /^[[:space:]]*errors[[:space:]]*$/ { print; sub(/errors.*/, "log"); done = 1 } { print }')"
  kubectl -n kube-system create configmap coredns --from-literal=Corefile="$corefile" --dry-run=client -o yaml | kubectl apply -f -
fi
# Steps 3 and 4: read a name that CoreDNS answered with NXDOMAIN to fetcher, then write the report.
fetcher_ip="$(kubectl -n starfleet-087-030-01-01 get pods -l app=fetcher --field-selector=status.phase=Running -o jsonpath='{.items[0].status.podIP}')"
name=""
for attempt in $(seq 1 30); do
  name="$(kubectl -n kube-system logs -l k8s-app=kube-dns --tail=2000 --prefix=false | grep NXDOMAIN | grep -F "] $fetcher_ip:" | grep -o ' IN nosuch[^ ]*' | head -n 1 | cut -d' ' -f3 || true)"
  [ -n "$name" ] && break
  sleep 10
done
if [ -z "$name" ]; then
  printf 'No NXDOMAIN answer to fetcher appeared in the CoreDNS logs\n' >&2
  exit 1
fi
kubectl -n starfleet-087-030-01-01 create configmap dns-audit \
  --from-literal=nxdomain-name="$name" \
  --from-literal=client-ip="$fetcher_ip" \
  --dry-run=client -o yaml | kubectl apply -f -
