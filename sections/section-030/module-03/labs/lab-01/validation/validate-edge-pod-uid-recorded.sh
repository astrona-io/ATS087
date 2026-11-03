#!/usr/bin/env bash
# The report holds the UID of the running edge pod
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=2000 2>/dev/null; }
live="$(kubectl -n starfleet get pod -l app=edge -o jsonpath='{.items[0].metadata.uid}' 2>/dev/null)"
[ -n "$live" ] || fail "edge-pod-uid: could not read the UID of the edge pod"
recorded="$(evidence starfleet log-report edge-pod-uid)"
[ "$recorded" = "$live" ] || fail "edge-pod-uid: expected '$live' but found '$recorded'"
pass "edge-pod-uid matches the live pod"
