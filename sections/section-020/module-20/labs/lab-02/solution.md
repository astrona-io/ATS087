# Restore Missing Traces At The Gateway — Solution

Keep `astrona submit --watch` running in a second terminal while you work. It grades the lab again after each change and shows which checks pass, without ending the attempt. Run the commands below in your first terminal.

## Step 1: look at the starting state

In the Jaeger UI tab, open the service list. It shows `backend` but not `edge`, or no service at all. The query API gives the same list:

```sh
kubectl -n starfleet-087-020-02-02 exec shuttle -- curl -s http://jaeger.monitoring-087-020-02-02.svc.cluster.local:16686/api/v3/services; echo
```

The requests reach `edge`, because `caller` gets answers, so the proxy runs. Either the proxy creates no spans, or the spans never reach Jaeger. Read the tracing block of the proxy configuration:

```sh
kubectl -n starfleet-087-020-02-02 get configmap edge-envoy -o jsonpath='{.data.envoy\.yaml}' | grep -B2 -A3 random_sampling
```

The setting `random_sampling` is the percentage of requests without a trace header that the proxy traces. Its value is `0`, so `edge` traces none of them. The tracer itself, `envoy.tracers.opentelemetry`, is set up and points at Jaeger.

## Step 2: sample every request (check `edge-samples-requests`)

Write the whole ConfigMap with `random_sampling` set to `100`. Nothing else changes.

Save this as `configmap-edge-envoy.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: edge-envoy
  namespace: starfleet-087-020-02-02
data:
  envoy.yaml: |
    static_resources:
      listeners:
      - name: http
        address:
          socket_address:
            address: 0.0.0.0
            port_value: 8080
        filter_chains:
        - filters:
          - name: envoy.filters.network.http_connection_manager
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.network.http_connection_manager.v3.HttpConnectionManager
              stat_prefix: edge
              generate_request_id: true
              tracing:
                random_sampling:
                  value: 100
                provider:
                  name: envoy.tracers.opentelemetry
                  typed_config:
                    "@type": type.googleapis.com/envoy.config.trace.v3.OpenTelemetryConfig
                    service_name: edge
                    grpc_service:
                      envoy_grpc:
                        cluster_name: jaeger
                      timeout: 1s
              access_log:
              - name: envoy.access_loggers.stdout
                typed_config:
                  "@type": type.googleapis.com/envoy.extensions.access_loggers.stream.v3.StdoutAccessLog
              http_filters:
              - name: envoy.filters.http.router
                typed_config:
                  "@type": type.googleapis.com/envoy.extensions.filters.http.router.v3.Router
              route_config:
                name: local
                virtual_hosts:
                - name: all
                  domains: ["*"]
                  routes:
                  - match:
                      prefix: "/"
                    route:
                      cluster: upstream
                      timeout: 30s
      clusters:
      - name: upstream
        type: STRICT_DNS
        connect_timeout: 2s
        load_assignment:
          cluster_name: upstream
          endpoints:
          - lb_endpoints:
            - endpoint:
                address:
                  socket_address:
                    address: backend-proxy.starfleet-087-020-02-02.svc.cluster.local
                    port_value: 8080
      - name: jaeger
        type: STRICT_DNS
        connect_timeout: 2s
        typed_extension_protocol_options:
          envoy.extensions.upstreams.http.v3.HttpProtocolOptions:
            "@type": type.googleapis.com/envoy.extensions.upstreams.http.v3.HttpProtocolOptions
            explicit_http_config:
              http2_protocol_options: {}
        load_assignment:
          cluster_name: jaeger
          endpoints:
          - lb_endpoints:
            - endpoint:
                address:
                  socket_address:
                    address: jaeger.monitoring-087-020-02-02.svc.cluster.local
                    port_value: 4317
```

Apply it:

```sh
kubectl apply -f configmap-edge-envoy.yaml
```

## Step 3: restart the proxy (check `edge-restarted`)

Envoy reads this static configuration only when it starts, so the running pod still samples 0 percent. Restart the Deployment and wait for the new pod:

```sh
kubectl -n starfleet-087-020-02-02 rollout restart deployment/edge
kubectl -n starfleet-087-020-02-02 rollout status deployment/edge --timeout=240s
```

## Step 4: create a new trace (check `new-trace-appears`)

Send a request without any trace header:

```sh
kubectl -n starfleet-087-020-02-02 exec shuttle -- curl -s -o /dev/null http://edge.starfleet-087-020-02-02.svc.cluster.local:8080/status/200
```

`edge` now starts a new trace for this request, and for every request of `caller` too. After a few seconds, reload the Jaeger UI tab, choose the service `edge` and search: the newest traces appear at the top of the list.

## Step 5: check both proxies in the trace (check `trace-spans-both-proxies`)

Open one of the new traces in the Jaeger UI. It shows a span of `edge` and, below it, a span of `backend`. `edge` sends a `traceparent` header with the sampled flag to `backend-proxy`, which follows that decision and records its own span in the same trace.

## Step 6: test it

Ask the query API for the services again:

```sh
kubectl -n starfleet-087-020-02-02 exec shuttle -- curl -s http://jaeger.monitoring-087-020-02-02.svc.cluster.local:16686/api/v3/services; echo
```

The list has `backend` and `edge`. The watch in your second terminal shows every check as passed.

## Step 7: submit

When every check passes, stop the watch and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Editing the ConfigMap is not enough: without the restart, the running proxy still samples 0 percent, and the restart check fails if you change the ConfigMap again afterwards without restarting. Change only `edge-envoy`. The `backend-proxy` already samples 100 percent, and it follows the decision of its caller when a `traceparent` header arrives, so changing it does not help.
