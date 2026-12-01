#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
corefile="$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}')"
if ! printf '%s\n' "$corefile" | grep -Eq '^[[:space:]]*log([[:space:]]|$)'; then
  corefile="$(printf '%s\n' "$corefile" | sed '0,/^\([[:space:]]*\)errors$/s//\1errors\n\1log/')"
  kubectl -n kube-system create configmap coredns --from-literal=Corefile="$corefile" --dry-run=client -o yaml | kubectl apply -f -
fi
fetcher_ip="$(kubectl -n starfleet get pod -l app=fetcher -o jsonpath='{.items[0].status.podIP}')"
name=""
for attempt in $(seq 1 30); do
  sleep 10
  name="$(kubectl -n kube-system logs -l k8s-app=kube-dns --tail=500 --prefix=false | grep NXDOMAIN | grep "$fetcher_ip" | sed -n 's/.*" *\(A\|AAAA\) IN \(nosuch[^ ]*\) .*/\2/p' | head -n 1)"
  [ -n "$name" ] && break
done
kubectl -n starfleet create configmap dns-audit --from-literal=nxdomain-name="$name" --from-literal=client-ip="$fetcher_ip" --dry-run=client -o yaml | kubectl apply -f -
