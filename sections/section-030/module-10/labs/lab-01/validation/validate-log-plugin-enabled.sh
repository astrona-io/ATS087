#!/usr/bin/env bash
# The Corefile of CoreDNS contains the log plugin
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
pod_ip() { kubectl -n "$1" get pod -l "app=$2" -o jsonpath='{.items[0].status.podIP}' 2>/dev/null; }
dns_logs() { kubectl -n kube-system logs -l k8s-app=kube-dns --tail=1000 --prefix=false 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=1000 2>/dev/null; }
corefile="$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' 2>/dev/null)"
[ -n "$corefile" ] || fail "the ConfigMap coredns has no Corefile"
printf '%s\n' "$corefile" | grep -Eq '^[[:space:]]*log([[:space:]]|$)' || fail "the Corefile has no log plugin line"
pass "the Corefile enables the log plugin"
