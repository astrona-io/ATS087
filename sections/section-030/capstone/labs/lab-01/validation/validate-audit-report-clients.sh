#!/usr/bin/env bash
# The report holds the DNS client and the denied HTTP client
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
pod_ip() { kubectl -n "$1" get pod -l "app=$2" -o jsonpath='{.items[0].status.podIP}' 2>/dev/null; }
dns_logs() { kubectl -n kube-system logs -l k8s-app=kube-dns --tail=1000 --prefix=false 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=1000 2>/dev/null; }
dns_live="$(pod_ip starfleet fetcher)"
http_live="$(pod_ip outpost drifter)"
[ -n "$dns_live" ] && [ -n "$http_live" ] || fail "could not read the live pod IPs"
dns_recorded="$(evidence starfleet audit-report dns-client-ip)"
http_recorded="$(evidence starfleet audit-report http-denied-client-ip)"
[ "$dns_recorded" = "$dns_live" ] || fail "dns-client-ip: expected '$dns_live' but found '$dns_recorded'"
[ "$http_recorded" = "$http_live" ] || fail "http-denied-client-ip: expected '$http_live' but found '$http_recorded'"
pass "both client addresses match the live pods"
