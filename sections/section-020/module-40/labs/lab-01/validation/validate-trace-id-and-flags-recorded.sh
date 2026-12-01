#!/usr/bin/env bash
# The report holds the trace ID and the sampled flags that the request carried
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
id="$(evidence starfleet propagation-report trace-id)"
[ "$id" = "5b8aa5a2d2c872e8321cf37308d69df2" ] || fail "trace-id: expected 5b8aa5a2d2c872e8321cf37308d69df2 but found '$id'"
flags="$(evidence starfleet propagation-report trace-flags)"
[ "$flags" = "01" ] || fail "trace-flags: expected 01 but found '$flags'"
pass "trace-id and trace-flags are correct"
