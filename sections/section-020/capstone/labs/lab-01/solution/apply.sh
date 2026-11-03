#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
config="$(kubectl -n starfleet get configmap edge-envoy -o jsonpath='{.data.envoy\.yaml}')"
fixed="$(printf '%s\n' "$config" | sed '/random_sampling:/{n;s/value: 0/value: 100/;}')"
kubectl -n starfleet create configmap edge-envoy --from-literal=envoy.yaml="$fixed" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n starfleet rollout restart deployment/edge
kubectl -n starfleet rollout status deployment/edge --timeout=180s
sleep 5
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null http://edge.starfleet.svc.cluster.local:8080/status/200
sleep 10
