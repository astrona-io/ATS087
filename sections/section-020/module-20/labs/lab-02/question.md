# Restore Missing Traces At The Gateway

Requests go through the Envoy proxy `edge` in `starfleet-087-020-02-02` to `backend-proxy` and the web server `probe`, and both proxies report spans to Jaeger in `monitoring-087-020-02-02`. Jaeger shows no new traces for the service `edge`, although the pod `caller` sends requests every few seconds and they succeed.

1. Fix the ConfigMap `edge-envoy` so that `edge` traces every request it handles, and keep its OpenTelemetry tracer.
2. Make the running `edge` pods use the fixed configuration.
3. Make sure a request without a trace header creates a new trace of `edge` in Jaeger.
4. Make sure that new trace holds spans from both proxies, `edge` and `backend`.

Constraints: do not change the Deployment `jaeger`, the proxy `backend-proxy` or the Deployment `caller`.
