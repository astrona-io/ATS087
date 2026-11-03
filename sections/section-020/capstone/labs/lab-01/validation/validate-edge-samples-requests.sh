#!/usr/bin/env bash
# The edge proxy configuration samples all requests
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# jaeger_api <path> [curl arguments]: calls the Jaeger query API from the shuttle pod.
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
command -v jq >/dev/null 2>&1 || fail "jq is required on the machine that runs the checks"
config="$(kubectl -n starfleet get configmap edge-envoy -o jsonpath='{.data.envoy\.yaml}' 2>/dev/null)"
[ -n "$config" ] || fail "the ConfigMap edge-envoy is missing"
value="$(printf '%s\n' "$config" | sed -n '/random_sampling:/{n;s/.*value: *\([0-9.]*\).*/\1/p;}')"
[ "$value" = "100" ] || [ "$value" = "100.0" ] || fail "random_sampling must be 100 but is '$value'"
pass "edge samples every request"
