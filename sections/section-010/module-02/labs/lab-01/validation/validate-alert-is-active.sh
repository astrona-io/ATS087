#!/usr/bin/env bash
# The alert is pending or firing for the NXDOMAIN answers of the cluster
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
for attempt in $(seq 1 18); do
  alerts="$(prom_api /api/v1/query --data-urlencode 'query=ALERTS{alertname="DnsNxdomainResponses"}')"
  case "$alerts" in *'"alertname":"DnsNxdomainResponses"'*) pass "the alert is pending or firing";; esac
  sleep 10
done
fail "the alert DnsNxdomainResponses never became pending or firing within 3 minutes"
