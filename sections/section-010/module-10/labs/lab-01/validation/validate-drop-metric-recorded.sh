#!/usr/bin/env bash
# The report names the node metric for dropped received packets
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
recorded="$(evidence starfleet network-report receive-drop-metric)"
[ "$recorded" = "node_network_receive_drop_total" ] || fail "receive-drop-metric: expected 'node_network_receive_drop_total' but found '$recorded'"
pass "receive-drop-metric is correct"
