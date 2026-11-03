#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
jaeger_url=http://jaeger.monitoring.svc.cluster.local:16686
slow=""
for attempt in $(seq 1 24); do
  slow="$(kubectl -n starfleet exec shuttle -- curl -s -G "$jaeger_url/api/traces" --data-urlencode service=edge --data-urlencode minDuration=2500ms --data-urlencode lookback=1h --data-urlencode limit=5)"
  [ -n "$(printf '%s' "$slow" | jq -r '.data[0].traceID // empty' 2>/dev/null)" ] && break
  sleep 10
done
trace_id="$(printf '%s' "$slow" | jq -r '.data[0].traceID')"
service="$(printf '%s' "$slow" | jq -r '.data[0] as $t | $t.spans | max_by(.duration) | $t.processes[.processID].serviceName')"
kubectl -n starfleet create configmap latency-report --from-literal=slow-trace-id="$trace_id" --from-literal=slow-path=/delay/3 --from-literal=slowest-service="$service" --dry-run=client -o yaml | kubectl apply -f -
