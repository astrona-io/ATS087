#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
trace_id=4bf92f3577b34da6a3ce929d0e0e4736
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -H "traceparent: 00-${trace_id}-00f067aa0ba902b7-01" http://edge.starfleet.svc.cluster.local:8080/delay/1
trace=""
for attempt in $(seq 1 12); do
  sleep 5
  trace="$(kubectl -n starfleet exec shuttle -- curl -s "http://jaeger.monitoring.svc.cluster.local:16686/api/traces/${trace_id}")"
  [ "$(printf '%s' "$trace" | jq -r '.data[0].spans | length' 2>/dev/null)" -ge 2 ] 2>/dev/null && break
done
services="$(printf '%s' "$trace" | jq -r '[.data[0].processes[].serviceName] | unique | join(",")')"
span_count="$(printf '%s' "$trace" | jq -r '.data[0].spans | length')"
longest="$(printf '%s' "$trace" | jq -r '.data[0] as $t | $t.spans | max_by(.duration) | $t.processes[.processID].serviceName')"
kubectl -n starfleet create configmap trace-report --from-literal=services="$services" --from-literal=span-count="$span_count" --from-literal=longest-service="$longest" --dry-run=client -o yaml | kubectl apply -f -
