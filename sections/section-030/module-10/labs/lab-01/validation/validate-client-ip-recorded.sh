#!/usr/bin/env bash
# The report holds the pod IP address of the client that sent the NXDOMAIN queries
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
pod_ip() { kubectl -n "$1" get pod -l "app=$2" -o jsonpath='{.items[0].status.podIP}' 2>/dev/null; }
dns_logs() { kubectl -n kube-system logs -l k8s-app=kube-dns --tail=1000 --prefix=false 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=1000 2>/dev/null; }
live="$(pod_ip starfleet fetcher)"
[ -n "$live" ] || fail "client-ip: could not read the pod IP of fetcher"
recorded="$(evidence starfleet dns-audit client-ip)"
[ "$recorded" = "$live" ] || fail "client-ip: expected '$live' but found '$recorded'"
pass "client-ip matches the pod IP of fetcher"
