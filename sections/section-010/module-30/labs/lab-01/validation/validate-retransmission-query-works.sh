#!/usr/bin/env bash
# The saved query is a retransmission ratio that Prometheus accepts
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
query="$(evidence starfleet saturation-report retransmission-query)"
[ -n "$query" ] || fail "retransmission-query is missing"
case "$query" in *RetransSegs*) ;; *) fail "the query must use node_netstat_Tcp_RetransSegs";; esac
case "$query" in *OutSegs*) ;; *) fail "the query must use node_netstat_Tcp_OutSegs";; esac
response="$(prom_api /api/v1/query --data-urlencode "query=$query")"
case "$response" in *'"status":"success"'*) ;; *) fail "Prometheus rejected the saved query";; esac
pass "the saved query is accepted by Prometheus"
