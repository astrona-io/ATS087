---
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Case study

Jaeger runs in `monitoring-087-020-02-01` and stores the spans it receives in memory. In `starfleet-087-020-02-01`, the Envoy proxy `edge` forwards each request to the Envoy proxy `backend-proxy`, which forwards it to the web server `probe`. Both proxies report a span for every request to Jaeger: `edge` as the service `edge`, `backend-proxy` as the service `backend`.

The pod `caller` sends `/status/200`, `/delay/1` and `/delay/3` through `edge` in a loop, so Jaeger holds traces of fast and slow requests. The pod `shuttle` has `curl`. The ConfigMap `latency-report` does not exist.
