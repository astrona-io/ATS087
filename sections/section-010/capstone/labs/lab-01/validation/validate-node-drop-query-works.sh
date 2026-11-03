#!/usr/bin/env bash
# The saved node query returns the receive drop rate per device
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
query="$(evidence starfleet network-baseline node-drop-query)"
[ -n "$query" ] || fail "node-drop-query is missing"
case "$query" in *node_network_receive_drop_total*) ;; *) fail "node-drop-query must use node_network_receive_drop_total";; esac
case "$query" in *rate\(*) ;; *) fail "node-drop-query must use rate()";; esac
response="$(prom_api /api/v1/query --data-urlencode "query=$query")"
case "$response" in *'"status":"success"'*) ;; *) fail "Prometheus rejected the saved query";; esac
case "$response" in *'"result":[]'*) fail "the saved query returned no series";; esac
pass "the saved node query returns data"
