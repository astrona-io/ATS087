#!/usr/bin/env bash
# The report holds the request path of the slow trace
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# jaeger_api <path> [curl arguments]: calls the Jaeger query API from the shuttle pod.
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
trace_id="$(evidence starfleet latency-report slow-trace-id)"
[ -n "$trace_id" ] || fail "slow-trace-id is missing"
recorded="$(evidence starfleet latency-report slow-path)"
[ "$recorded" = "/delay/3" ] || fail "slow-path: expected '/delay/3' but found '$recorded'"
jaeger_api "/api/traces/$trace_id" | grep -q '/delay/3' || fail "the trace $trace_id does not contain the path /delay/3"
pass "slow-path matches the trace"
