#!/usr/bin/env bash
# The report holds a name that CoreDNS answered with NXDOMAIN in its logs
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
pod_ip() { kubectl -n "$1" get pod -l "app=$2" -o jsonpath='{.items[0].status.podIP}' 2>/dev/null; }
dns_logs() { kubectl -n kube-system logs -l k8s-app=kube-dns --tail=1000 --prefix=false 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=1000 2>/dev/null; }
name="$(evidence starfleet dns-audit nxdomain-name)"
[ -n "$name" ] || fail "nxdomain-name is missing"
fetcher_ip="$(pod_ip starfleet fetcher)"
[ -n "$fetcher_ip" ] || fail "could not read the pod IP of fetcher"
dns_logs | grep NXDOMAIN | grep -F "$fetcher_ip" | grep -qF " $name " || fail "no CoreDNS log line shows NXDOMAIN for '$name' from fetcher; check the name and the trailing dot"
pass "nxdomain-name appears in the CoreDNS logs with NXDOMAIN"
