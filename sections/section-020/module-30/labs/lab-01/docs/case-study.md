---
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Case study

Jaeger version 2 runs in `monitoring-087-020-03-01` as the Deployment `jaeger`. It is an OpenTelemetry Collector build that reads its configuration from the ConfigMap `jaeger-config`: the receiver `otlp` takes spans on ports 4317 and 4318, the exporter `jaeger_storage_exporter` writes them to an in-memory store, and the extension `jaeger_query` answers queries on port 16686.

The `traces` pipeline joins the receiver and the exporter directly, without a processor. In `starfleet-087-020-03-01`, the Envoy proxies `edge` and `backend-proxy` send a span for every request that the pod `caller` makes, and the pod `shuttle` has `curl`.
