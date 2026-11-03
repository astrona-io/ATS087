#!/usr/bin/env bash
# The Jaeger configuration defines a batch processor with a batch size of 512
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
jaeger_api() { kubectl -n starfleet exec shuttle -- curl -s -m 10 -G "http://jaeger.monitoring.svc.cluster.local:16686$1" "${@:2}" 2>/dev/null; }
config="$(kubectl -n monitoring get configmap jaeger-config -o 'jsonpath={.data.config\.yaml}' 2>/dev/null)"
case "$config" in *processors:*batch:*) ;; *) fail "the configuration has no batch processor";; esac
case "$config" in *send_batch_size:\ 512*) ;; *) fail "the batch processor must set send_batch_size: 512";; esac
pass "the batch processor is defined"
