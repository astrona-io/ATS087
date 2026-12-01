#!/usr/bin/env bash
# The report names the pod that receives the most traffic
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
live="$(prom_api /api/v1/query --data-urlencode 'query=topk(1, sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m])))' | sed -n 's/.*"pod":"\([^"]*\)".*/\1/p')"
[ -n "$live" ] || fail "busiest-receiver-pod: Prometheus returned no pod yet, wait and submit again"
recorded="$(evidence starfleet network-report busiest-receiver-pod)"
[ "$recorded" = "$live" ] || fail "busiest-receiver-pod: expected '$live' but found '$recorded'"
pass "busiest-receiver-pod matches the live query"
