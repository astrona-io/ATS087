---
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Case study

Jaeger runs in `monitoring-087-020-01-01` and stores the spans it receives in memory. In `starfleet-087-020-01-01`, the Envoy proxy `edge` forwards each request to the Envoy proxy `backend-proxy`, which forwards it to the web server `probe`. Both proxies report a span for every request to Jaeger: `edge` as the service `edge`, `backend-proxy` as the service `backend`. The pod `caller` sends requests through `edge` in a loop, and the pod `shuttle` has `curl` for your own requests.

Nobody has sent a request with the trace ID `4bf92f3577b34da6a3ce929d0e0e4736` yet, and the ConfigMap `trace-report` does not exist.
