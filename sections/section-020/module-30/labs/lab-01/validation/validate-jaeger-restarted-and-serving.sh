#!/usr/bin/env bash
# Jaeger runs again with the new configuration and lists the service edge
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
kubectl -n monitoring rollout status deployment/jaeger --timeout=60s >/dev/null 2>&1 || fail "the Deployment jaeger is not ready"
services="$(jaeger_api /api/services | jq -r '.data[]?' 2>/dev/null)"
case "$services" in *edge*) ;; *) fail "Jaeger does not list the service edge yet; wait and submit again";; esac
pass "Jaeger is ready and lists the service edge"
