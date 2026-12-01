# Add The Client Address To Gateway Access Logs — Solution

You solve this lab with a new access log format, a restart of the proxy and one report ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read a few lines of the proxy log and the configuration behind it:

```sh
kubectl -n starfleet-087-030-02-01 logs deployment/edge --tail=5
kubectl -n starfleet-087-030-02-01 get configmap edge-envoy -o jsonpath='{.data.envoy\.yaml}'
```

Each request line is in the default text format: the time, the request in double quotes, the response code, then sizes, times, headers and the upstream host. No field names the address of the client that opened the connection. In the configuration, the `access_log` entry of the listener has a `typed_config` with only an `@type` line, which means the default format.

## Step 2: switch the access log to JSON (check `json-log-has-client`)

A `log_format` with `json_format` makes Envoy write one JSON object per request. Each key is a field name you choose, and each value is a format command. `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` is the address of the client connection without the port.

Save this as `configmap-edge-envoy.yaml`. It is the starting ConfigMap with six new lines below the `@type` of the access log:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: edge-envoy
  namespace: starfleet-087-030-02-01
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
              access_log:
              - name: envoy.access_loggers.stdout
                typed_config:
                  "@type": type.googleapis.com/envoy.extensions.access_loggers.stream.v3.StdoutAccessLog
                  log_format:
                    json_format:
                      client: "%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%"
                      method: "%REQ(:METHOD)%"
                      path: "%REQ(:PATH)%"
                      status: "%RESPONSE_CODE%"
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
                      prefix: "/admin"
                    direct_response:
                      status: 403
                      body:
                        inline_string: "forbidden"
                  - match:
                      prefix: "/"
                    route:
                      cluster: probe
      clusters:
      - name: probe
        type: STRICT_DNS
        connect_timeout: 2s
        load_assignment:
          cluster_name: probe
          endpoints:
          - lb_endpoints:
            - endpoint:
                address:
                  socket_address:
                    address: probe.starfleet-087-030-02-01.svc.cluster.local
                    port_value: 9898
```

Apply it:

```sh
kubectl apply -f configmap-edge-envoy.yaml
```

## Step 3: restart the proxy (check `json-log-has-client`)

Envoy reads its configuration file only when it starts, so a changed ConfigMap does nothing to the running pod. Restart the Deployment and wait for the new pod:

```sh
kubectl -n starfleet-087-030-02-01 rollout restart deployment/edge
kubectl -n starfleet-087-030-02-01 rollout status deployment/edge --timeout=180s
```

## Step 4: read the denied requests and write the report (checks `client-ip-recorded` and `path-and-status-recorded`)

Wait a few seconds for new requests, then read the JSON lines with the status 403:

```sh
kubectl -n starfleet-087-030-02-01 logs deployment/edge --tail=20 | grep 403
```

Each line now names the client, the method, the path and the status. The client address of the denied lines is the pod IP of `drifter` in `outpost-087-030-02-01`, and you can confirm it with `kubectl -n outpost-087-030-02-01 get pod drifter -o wide`. Write the three values into the report:

```sh
DRIFTER_IP=$(kubectl -n outpost-087-030-02-01 get pod drifter -o jsonpath='{.status.podIP}')
kubectl -n starfleet-087-030-02-01 create configmap access-audit \
  --from-literal=denied-client-ip="$DRIFTER_IP" \
  --from-literal=denied-path=/admin \
  --from-literal=denied-status=403
```

## Step 5: test the report

Compare the report with a denied log line:

```sh
kubectl -n starfleet-087-030-02-01 get configmap access-audit -o yaml
kubectl -n starfleet-087-030-02-01 logs deployment/edge --tail=20 | grep 403 | tail -n 1
```

The address, path and status in the report must be the ones in that line.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Do not stop after `kubectl apply`. Envoy keeps its old format until the pod restarts, so the log stays in text until you run `kubectl rollout restart`.
>
> Do not use `%DOWNSTREAM_REMOTE_ADDRESS%` for the client field. It includes the port, and the task asks for the address alone.
>
> Indent `log_format` at the same level as `@type` inside `typed_config`. A wrong indent makes Envoy reject the file, and the new pod never becomes ready.
