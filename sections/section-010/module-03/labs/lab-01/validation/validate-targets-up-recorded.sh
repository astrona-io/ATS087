#!/usr/bin/env bash
# The report holds the live number of targets that are up
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
prom_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://prometheus.monitoring.svc.cluster.local:9090$1" "${@:2}" 2>/dev/null; }
live="$(prom_api /api/v1/query --data-urlencode 'query=count(up == 1)' | sed -n 's/.*"value":\[[^,]*,"\([0-9]*\)".*/\1/p')"
[ -n "$live" ] || fail "targets-up: Prometheus returned no value yet, wait and submit again"
recorded="$(evidence starfleet saturation-report targets-up)"
[ "$recorded" = "$live" ] || fail "targets-up: expected '$live' but found '$recorded'"
pass "targets-up matches the live count"
