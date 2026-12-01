# Find A Trace By Its Trace ID

A request to the `probe` web server in `starfleet-087-020-01-01` passes through the Envoy proxies `edge` and `backend-proxy`, and both report spans to Jaeger in `monitoring-087-020-01-01`. The platform team wants a record of one request that you can find again by a trace ID you chose.

1. From the pod `shuttle`, send one request to `http://edge.starfleet-087-020-01-01.svc.cluster.local:8080/delay/1` with the header `traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01`, so that Jaeger holds the trace `4bf92f3577b34da6a3ce929d0e0e4736`.
2. Create the ConfigMap `trace-report` in `starfleet-087-020-01-01` with the key `services`: the services that have a span in that trace, sorted alphabetically and joined by commas without spaces.
3. Add the key `span-count`: the number of spans in that trace.
4. Add the key `longest-service`: the service that owns the longest span of that trace.

Constraints: change no workload and no configuration; the only new object is the ConfigMap `trace-report`.
