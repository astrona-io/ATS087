#!/usr/bin/env bash
# The report holds the parent span ID that the client sent, and a span refers to it
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
recorded="$(evidence starfleet propagation-report client-parent-span-id)"
[ "$recorded" = "051581bf3cb55c13" ] || fail "client-parent-span-id: expected 051581bf3cb55c13 but found '$recorded'"
trace="$(jaeger_api /api/traces/5b8aa5a2d2c872e8321cf37308d69df2)"
found="$(printf '%s' "$trace" | jq -r --arg id "$recorded" '[.data[0].spans[].references[]? | select(.spanID == $id)] | length' 2>/dev/null)"
[ -n "$found" ] && [ "$found" -ge 1 ] 2>/dev/null || fail "no span of the trace refers to the parent span $recorded"
pass "a span of the trace refers to the parent span of the client"
