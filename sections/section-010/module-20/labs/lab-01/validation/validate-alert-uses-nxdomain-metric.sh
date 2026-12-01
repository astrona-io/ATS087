#!/usr/bin/env bash
# The rule expression uses the CoreDNS response metric filtered on NXDOMAIN
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
# prom_api <path> [curl arguments]: calls the Prometheus HTTP API from the shuttle pod.
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
rules="$(prom_api /api/v1/rules --data-urlencode 'type=alert')"
case "$rules" in *DnsNxdomainResponses*) ;; *) fail "the alert DnsNxdomainResponses is not loaded";; esac
case "$rules" in *coredns_dns_responses_total*) ;; *) fail "the rule expression must use coredns_dns_responses_total";; esac
case "$rules" in *NXDOMAIN*) ;; *) fail "the rule expression must filter on rcode NXDOMAIN";; esac
pass "the rule expression uses the NXDOMAIN response counter"
