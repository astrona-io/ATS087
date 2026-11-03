#!/usr/bin/env bash
# A new request without a trace header creates a trace in Jaeger
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# jaeger_api <path> [curl arguments]: calls the Jaeger query API from the shuttle pod.
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
for attempt in $(seq 1 6); do
  kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -m 5 http://edge.starfleet.svc.cluster.local:8080/status/200
  sleep 5
  count="$(jaeger_api /api/traces --data-urlencode service=edge --data-urlencode lookback=2m --data-urlencode limit=20 | jq -r '.data | length' 2>/dev/null)"
  [ -n "$count" ] && [ "$count" -ge 1 ] 2>/dev/null && pass "Jaeger holds new traces of the service edge"
done
fail "Jaeger has no trace of the service edge from the last 2 minutes; check the sampling and restart the proxy"
