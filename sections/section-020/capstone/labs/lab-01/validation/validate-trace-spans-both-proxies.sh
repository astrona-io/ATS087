#!/usr/bin/env bash
# The new trace has spans from the edge and the backend proxy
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
  services="$(jaeger_api /api/traces --data-urlencode service=edge --data-urlencode lookback=2m --data-urlencode limit=20 | jq -r '[.data[] | [.processes[].serviceName] | unique | join(",")] | .[]' 2>/dev/null)"
  printf '%s\n' "$services" | grep -qx 'backend,edge' && pass "a recent trace has spans from edge and backend"
done
fail "no recent trace has spans from both edge and backend"
