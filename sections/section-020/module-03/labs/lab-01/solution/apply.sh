#!/usr/bin/env bash
# Reference solution. Run only by `astrona test`.
set -euo pipefail
kubectl -n monitoring get configmap jaeger-config -o jsonpath='{.data.config\.yaml}' > /tmp/ats087-jaeger.yaml
sed -i.bak -e 's/^exporters:$/processors:\n  batch:\n    send_batch_size: 512\n    timeout: 5s\nexporters:/' -e 's/^      receivers: \[otlp\]$/      receivers: [otlp]\n      processors: [batch]/' /tmp/ats087-jaeger.yaml
kubectl -n monitoring create configmap jaeger-config --from-file=config.yaml=/tmp/ats087-jaeger.yaml --dry-run=client -o yaml | kubectl apply -f -
rm -f /tmp/ats087-jaeger.yaml /tmp/ats087-jaeger.yaml.bak
kubectl -n monitoring rollout restart deployment/jaeger
kubectl -n monitoring rollout status deployment/jaeger --timeout=240s
sleep 45
