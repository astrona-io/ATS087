#!/usr/bin/env bash
# The expression uses histogram_quantile on the CoreDNS duration buckets
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
rules="$(prom_api /api/v1/rules --data-urlencode 'type=alert')"
case "$rules" in *histogram_quantile*coredns_dns_request_duration_seconds_bucket*) ;; *) fail "the expression must use histogram_quantile on coredns_dns_request_duration_seconds_bucket";; esac
pass "the expression uses histogram_quantile on the CoreDNS duration buckets"
