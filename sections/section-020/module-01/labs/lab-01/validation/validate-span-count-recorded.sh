#!/usr/bin/env bash
# The report holds the live number of spans in the trace
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# jaeger_api <path> [curl arguments]: calls the Jaeger query API from the shuttle pod.
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
live="$(jaeger_api /api/traces/4bf92f3577b34da6a3ce929d0e0e4736 | jq -r '.data[0].spans | length' 2>/dev/null)"
[ -n "$live" ] || fail "span-count: could not read the live trace"
recorded="$(evidence starfleet trace-report span-count)"
[ "$recorded" = "$live" ] || fail "span-count: expected '$live' but found '$recorded'"
pass "span-count matches the live trace"
