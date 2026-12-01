#!/usr/bin/env bash
# The alert has the label severity page and waits 120 seconds
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
rules="$(prom_api /api/v1/rules --data-urlencode 'type=alert')"
case "$rules" in *'"severity":"page"'*) ;; *) fail "the alert must have the label severity: page";; esac
case "$rules" in *'"duration":120'*) ;; *) fail "the alert must have for: 2m";; esac
pass "the alert has the severity label and a 2 minute duration"
