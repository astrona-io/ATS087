#!/usr/bin/env bash
# Jaeger holds the trace with at least two services
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
trace="$(jaeger_api /api/traces/5b8aa5a2d2c872e8321cf37308d69df2)"
count="$(printf '%s' "$trace" | jq -r '[.data[0].processes[].serviceName] | unique | length' 2>/dev/null)"
[ -n "$count" ] && [ "$count" -ge 2 ] 2>/dev/null || fail "the trace 5b8aa5a2d2c872e8321cf37308d69df2 does not hold spans of two services yet"
pass "the trace holds spans of $count services"
