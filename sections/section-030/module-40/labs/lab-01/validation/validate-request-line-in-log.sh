#!/usr/bin/env bash
# The edge log holds a line with the identifier audit-ats087-0001
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=2000 2>/dev/null; }
edge_logs | grep -q 'audit-ats087-0001' || fail "the edge log has no line with audit-ats087-0001; send the request first"
id="$(evidence starfleet audit-record request-id)"
[ "$id" = "audit-ats087-0001" ] || fail "request-id: expected audit-ats087-0001 but found '$id'"
pass "the log holds the request and the report names it"
