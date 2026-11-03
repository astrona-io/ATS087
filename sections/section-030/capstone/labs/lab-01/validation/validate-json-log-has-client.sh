#!/usr/bin/env bash
# The edge proxy writes JSON access logs that contain the client address of denied requests
set -uo pipefail
fail() { echo "FAIL: $*"; exit 1; }
pass() { echo "PASS: $*"; exit 0; }
evidence() { kubectl -n "$1" get configmap "$2" -o "jsonpath={.data['$3']}" 2>/dev/null; }
pod_ip() { kubectl -n "$1" get pod -l "app=$2" -o jsonpath='{.items[0].status.podIP}' 2>/dev/null; }
dns_logs() { kubectl -n kube-system logs -l k8s-app=kube-dns --tail=1000 --prefix=false 2>/dev/null; }
edge_logs() { kubectl -n starfleet logs deployment/edge --tail=1000 2>/dev/null; }
drifter_ip="$(pod_ip outpost drifter)"
[ -n "$drifter_ip" ] || fail "could not read the pod IP of drifter"
for attempt in $(seq 1 12); do
  if edge_logs | grep '^{' | grep -F "$drifter_ip" | grep -q '403'; then
    pass "the edge log has JSON lines with the client address and status 403"
  fi
  sleep 5
done
fail "no JSON log line of edge contains $drifter_ip and 403; change the access log format and restart the Deployment"
