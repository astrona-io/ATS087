#!/usr/bin/env bash
# The report names the directory of the pod logs on the node
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=2000 2>/dev/null; }
v="$(evidence starfleet log-report log-directory)"
[ "$v" = "/var/log/pods" ] || fail "log-directory: expected /var/log/pods but found '$v'"
pass "log-directory is correct"
