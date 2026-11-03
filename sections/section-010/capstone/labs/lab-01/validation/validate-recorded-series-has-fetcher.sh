#!/usr/bin/env bash
# The recorded metric holds a series for the fetcher pod
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
for attempt in $(seq 1 12); do
  response="$(prom_api /api/v1/query --data-urlencode 'query=pod:network_receive_bytes:rate1m{pod=~"fetcher-.*"}')"
  case "$response" in *'"pod":"fetcher-'*) pass "the recorded metric holds a series for fetcher";; esac
  sleep 10
done
fail "the recorded metric has no series for the fetcher pod after 2 minutes"
