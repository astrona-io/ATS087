#!/usr/bin/env bash
# The report holds the path that the log shows for the request
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=2000 2>/dev/null; }
line="$(edge_logs | grep 'audit-ats087-0001' | tail -n 1)"
[ -n "$line" ] || fail "the edge log has no line with audit-ats087-0001"
live="$(printf '%s\n' "$line" | awk -F'"' '{print $2}' | awk '{print $2}')"
recorded="$(evidence starfleet audit-record request-path)"
[ "$recorded" = "$live" ] || fail "request-path: expected '$live' but found '$recorded'"
pass "request-path matches the log"
