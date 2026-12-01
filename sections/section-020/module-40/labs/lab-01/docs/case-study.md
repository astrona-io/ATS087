---
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Case study

Jaeger runs in `monitoring-087-020-04-01` and stores the spans it receives in memory. In `starfleet-087-020-04-01`, the Envoy proxy `edge` forwards each request to the Envoy proxy `backend-proxy`, which forwards it to the web server `probe`. Both proxies read and write the `traceparent` header and report a span for every request: `edge` as the service `edge`, `backend-proxy` as the service `backend`.

The pod `shuttle` has `curl` for your own requests. Nobody has sent the trace ID `5b8aa5a2d2c872e8321cf37308d69df2` yet, and the ConfigMap `propagation-report` does not exist.
