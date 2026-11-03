#!/usr/bin/env bash
# Prometheus has loaded the recording rule pod:network_receive_bytes:rate1m and the rule is healthy
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
rules="$(prom_api /api/v1/rules --data-urlencode 'type=record')"
case "$rules" in *'"name":"pod:network_receive_bytes:rate1m"'*) ;; *) fail "Prometheus has not loaded the recording rule; apply the ConfigMap and reload Prometheus";; esac
case "$rules" in *container_network_receive_bytes_total*) ;; *) fail "the recording rule must use container_network_receive_bytes_total";; esac
case "$rules" in *'"health":"err"'*) fail "Prometheus reports an unhealthy rule";; esac
pass "the recording rule is loaded and healthy"
