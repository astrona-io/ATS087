#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
prom_url=http://prometheus.monitoring.svc.cluster.local:9090
cat > /tmp/ats087-capstone-rules.yaml <<'RULES'
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-rules
  namespace: monitoring
data:
  starfleet.yml: |
    groups:
    - name: starfleet-baseline
      rules:
      - record: job:up:count
        expr: count by (job) (up)
    - name: network-baseline
      rules:
      - record: pod:network_receive_bytes:rate1m
        expr: sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[1m]))
RULES
kubectl apply -f /tmp/ats087-capstone-rules.yaml
rm -f /tmp/ats087-capstone-rules.yaml
pod=""
for attempt in $(seq 1 24); do
  sleep 10
  kubectl -n starfleet exec shuttle -- curl -s -X POST "$prom_url/-/reload" || true
  pod="$(kubectl -n starfleet exec shuttle -- curl -s -G "$prom_url/api/v1/query" --data-urlencode 'query=topk(1, pod:network_receive_bytes:rate1m)' | sed -n 's/.*"pod":"\([^"]*\)".*/\1/p')"
  [ -n "$pod" ] && break
done
kubectl -n starfleet create configmap network-baseline \
  --from-literal=busiest-receiver-pod="$pod" \
  --from-literal=node-drop-query='rate(node_network_receive_drop_total[5m])' \
  --dry-run=client -o yaml | kubectl apply -f -
