#!/usr/bin/env bash
# The saved query returns per-pod receive rates from Prometheus
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
query="$(evidence starfleet network-report pod-receive-query)"
[ -n "$query" ] || fail "pod-receive-query is missing"
case "$query" in *container_network_receive_bytes_total*) ;; *) fail "pod-receive-query must use container_network_receive_bytes_total";; esac
case "$query" in *rate\(*) ;; *) fail "pod-receive-query must use rate()";; esac
response="$(prom_api /api/v1/query --data-urlencode "query=$query")"
case "$response" in *'"status":"success"'*) ;; *) fail "Prometheus rejected the saved query";; esac
case "$response" in *'"result":[]'*) fail "the saved query returned no series";; esac
pass "the saved query returns per-pod receive rates"
