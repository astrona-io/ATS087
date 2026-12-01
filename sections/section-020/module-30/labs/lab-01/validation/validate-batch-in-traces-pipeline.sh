#!/usr/bin/env bash
# The traces pipeline lists the batch processor
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
config="$(kubectl -n monitoring get configmap jaeger-config -o 'jsonpath={.data.config\.yaml}' 2>/dev/null)"
printf '%s\n' "$config" | grep -q 'processors: \[batch\]' || fail "the traces pipeline must list processors: [batch]"
pass "the traces pipeline uses the batch processor"
