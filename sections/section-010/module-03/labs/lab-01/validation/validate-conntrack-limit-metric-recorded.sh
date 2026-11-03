#!/usr/bin/env bash
# The report names the metric for the conntrack table size
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
v="$(evidence starfleet saturation-report conntrack-limit-metric)"
[ "$v" = "node_nf_conntrack_entries_limit" ] || fail "conntrack-limit-metric: expected node_nf_conntrack_entries_limit but found '$v'"
pass "conntrack-limit-metric is correct"
