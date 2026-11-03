#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
cat > /tmp/ats087-prometheus-rules.yaml <<'RULES'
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
    - name: dns-latency
      rules:
      - alert: DnsSlowAnswers
        expr: histogram_quantile(0.95, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m]))) > 0.5
        for: 2m
        labels:
          severity: page
RULES
kubectl apply -f /tmp/ats087-prometheus-rules.yaml
rm -f /tmp/ats087-prometheus-rules.yaml
for attempt in $(seq 1 12); do
  sleep 10
  kubectl -n starfleet exec shuttle -- curl -s -X POST http://prometheus.monitoring.svc.cluster.local:9090/-/reload
  if kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/rules | grep -q DnsSlowAnswers; then break; fi
done
