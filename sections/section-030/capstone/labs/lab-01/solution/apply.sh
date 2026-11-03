#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
corefile="$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}')"
corefile="$(printf '%s\n' "$corefile" | sed '0,/^\([[:space:]]*\)errors$/s//\1errors\n\1log . {\n\1    class denial\n\1}/')"
kubectl -n kube-system create configmap coredns --from-literal=Corefile="$corefile" --dry-run=client -o yaml | kubectl apply -f -
config="$(kubectl -n starfleet get configmap edge-envoy -o jsonpath='{.data.envoy\.yaml}')"
json_block='                  "@type": type.googleapis.com/envoy.extensions.access_loggers.stream.v3.StdoutAccessLog\n                  log_format:\n                    json_format:\n                      client: "%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%"\n                      method: "%REQ(:METHOD)%"\n                      path: "%REQ(:PATH)%"\n                      status: "%RESPONSE_CODE%"'
fixed="$(printf '%s\n' "$config" | sed "s|^ *\"@type\": type.googleapis.com/envoy.extensions.access_loggers.stream.v3.StdoutAccessLog\$|$json_block|")"
kubectl -n starfleet create configmap edge-envoy --from-literal=envoy.yaml="$fixed" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n starfleet rollout restart deployment/edge
kubectl -n starfleet rollout status deployment/edge --timeout=180s
fetcher_ip="$(kubectl -n starfleet get pod -l app=fetcher -o jsonpath='{.items[0].status.podIP}')"
drifter_ip="$(kubectl -n outpost get pod drifter -o jsonpath='{.status.podIP}')"
kubectl -n starfleet create configmap audit-report --from-literal=dns-client-ip="$fetcher_ip" --from-literal=http-denied-client-ip="$drifter_ip" --from-literal=http-denied-path=/admin --dry-run=client -o yaml | kubectl apply -f -
sleep 120
