#!/usr/bin/env bash
# The report holds the denied path and the status code
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
pod_ip() { kubectl -n "$1" get pod -l "app=$2" -o jsonpath='{.items[0].status.podIP}' 2>/dev/null; }
dns_logs() { kubectl -n kube-system logs -l k8s-app=kube-dns --tail=1000 --prefix=false 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=1000 2>/dev/null; }
path="$(evidence starfleet access-audit denied-path)"
status="$(evidence starfleet access-audit denied-status)"
[ "$path" = "/admin" ] || fail "denied-path: expected '/admin' but found '$path'"
[ "$status" = "403" ] || fail "denied-status: expected '403' but found '$status'"
pass "denied-path and denied-status are correct"
