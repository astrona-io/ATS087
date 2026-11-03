#!/usr/bin/env bash
# The report lists the services that took part in the trace
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# jaeger_api <path> [curl arguments]: calls the Jaeger query API from the shuttle pod.
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
live="$(jaeger_api /api/traces/4bf92f3577b34da6a3ce929d0e0e4736 | jq -r '[.data[0].processes[].serviceName] | unique | join(",")' 2>/dev/null)"
[ -n "$live" ] || fail "services: could not read the live trace"
recorded="$(evidence starfleet trace-report services)"
[ "$recorded" = "$live" ] || fail "services: expected '$live' but found '$recorded'"
pass "services matches the live trace"
