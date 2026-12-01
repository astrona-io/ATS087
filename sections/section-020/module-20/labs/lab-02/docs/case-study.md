---
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Case study

Jaeger runs in `monitoring-087-020-02-02` and stores the spans it receives in memory. In `starfleet-087-020-02-02`, the Envoy proxy `edge` forwards each request to the Envoy proxy `backend-proxy`, which forwards it to the web server `probe`. Each proxy reads its static configuration from a ConfigMap, `edge-envoy` and `backend-proxy-envoy`, and reports spans to Jaeger over OTLP: `edge` as the service `edge`, `backend-proxy` as the service `backend`.

The pod `caller` sends requests through `edge` every few seconds, and they succeed. Jaeger shows no new traces of `edge`. The pod `shuttle` has `curl`.
