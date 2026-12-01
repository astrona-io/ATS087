#!/usr/bin/env bash
# Prometheus has loaded the alert rule DnsNxdomainResponses and the rule is healthy
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
rules="$(prom_api /api/v1/rules --data-urlencode 'type=alert')"
case "$rules" in *'"name":"DnsNxdomainResponses"'*) ;; *) fail "Prometheus has not loaded the alert DnsNxdomainResponses; apply the ConfigMap and reload Prometheus";; esac
case "$rules" in *'"name":"dns-health"'*) ;; *) fail "the rule group dns-health is missing";; esac
case "$rules" in *'"health":"err"'*) fail "Prometheus reports an unhealthy rule";; esac
pass "the alert DnsNxdomainResponses is loaded and healthy"
