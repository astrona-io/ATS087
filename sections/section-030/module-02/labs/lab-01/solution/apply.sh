#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
config="$(kubectl -n starfleet get configmap edge-envoy -o jsonpath='{.data.envoy\.yaml}')"
json_block='                  "@type": type.googleapis.com/envoy.extensions.access_loggers.stream.v3.StdoutAccessLog\n                  log_format:\n                    json_format:\n                      client: "%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%"\n                      method: "%REQ(:METHOD)%"\n                      path: "%REQ(:PATH)%"\n                      status: "%RESPONSE_CODE%"'
fixed="$(printf '%s\n' "$config" | sed "s|^ *\"@type\": type.googleapis.com/envoy.extensions.access_loggers.stream.v3.StdoutAccessLog\$|$json_block|")"
kubectl -n starfleet create configmap edge-envoy --from-literal=envoy.yaml="$fixed" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n starfleet rollout restart deployment/edge
kubectl -n starfleet rollout status deployment/edge --timeout=180s
sleep 15
drifter_ip="$(kubectl -n outpost get pod drifter -o jsonpath='{.status.podIP}')"
kubectl -n starfleet create configmap access-audit --from-literal=denied-client-ip="$drifter_ip" --from-literal=denied-path=/admin --from-literal=denied-status=403 --dry-run=client -o yaml | kubectl apply -f -
