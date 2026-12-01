#!/usr/bin/env bash
# The report holds a count of 403 lines that the edge log supports
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=2000 2>/dev/null; }
live="$(edge_logs | grep -c '" 403 ')"
recorded="$(evidence starfleet log-report denied-count)"
case "$recorded" in ''|*[!0-9]*) fail "denied-count must be a plain number, found '$recorded'";; esac
[ "$recorded" -ge 1 ] || fail "denied-count must be at least 1"
[ "$recorded" -le "$live" ] || fail "denied-count: $recorded is higher than the $live lines in the log"
pass "denied-count is supported by the log"
