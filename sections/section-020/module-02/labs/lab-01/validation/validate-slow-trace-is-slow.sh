#!/usr/bin/env bash
# The reported trace ID belongs to a trace with a span longer than 2.9 seconds
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# jaeger_api <path> [curl arguments]: calls the Jaeger query API from the shuttle pod.
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
trace_id="$(evidence starfleet latency-report slow-trace-id)"
[ -n "$trace_id" ] || fail "slow-trace-id is missing"
longest="$(jaeger_api "/api/traces/$trace_id" | jq -r '[.data[0].spans[].duration] | max' 2>/dev/null)"
[ -n "$longest" ] && [ "$longest" != "null" ] || fail "Jaeger has no trace $trace_id"
[ "$longest" -ge 2900000 ] 2>/dev/null || fail "the longest span of trace $trace_id lasted $longest microseconds, expected at least 2900000"
pass "the reported trace has a span longer than 2.9 seconds"
