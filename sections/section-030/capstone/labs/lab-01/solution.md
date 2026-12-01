# Traffic Audit Capstone — Solution

You solve this lab with a change to the Corefile, a new access log format for the proxy, a restart of the proxy and one report ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the Corefile, the proxy log and the pods with their addresses:

```sh
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'
kubectl -n starfleet-087-030-cap logs deployment/edge --tail=5
kubectl -n starfleet-087-030-cap get pods -o wide
kubectl -n outpost-087-030-cap get pods -o wide
```

The Corefile has no `log` line, and the proxy log lines have no field with the address of the client.

## Step 2: log only denied DNS answers (check `dns-logs-denials-only`)

The `log` plugin takes a block. The `class` line inside it picks which answers to log: `denial` means NXDOMAIN (the name does not exist) and NODATA (the name exists, but not with that record type). Open the ConfigMap in your editor:

```sh
kubectl -n kube-system edit configmap coredns
```

Add this block right below `errors`, with the same indent, and save:

```text
    errors
    log . {
        class denial
    }
```

You do not restart CoreDNS. The kubelet updates the mounted Corefile and the `reload` plugin loads it, which takes up to about two minutes.

## Step 3: switch the proxy log to JSON (check `json-log-has-client`)

A `log_format` with `json_format` makes Envoy write one JSON object per request. `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` is the address of the client connection without the port.

Save this as `configmap-edge-envoy.yaml`. It is the starting ConfigMap with six new lines below the `@type` of the access log:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: edge-envoy
  namespace: starfleet-087-030-cap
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
                    address: probe.starfleet-087-030-cap.svc.cluster.local
                    port_value: 9898
```

Apply it:

```sh
kubectl apply -f configmap-edge-envoy.yaml
```

## Step 4: restart the proxy (check `json-log-has-client`)

Envoy reads its configuration file only when it starts. Restart the Deployment and wait for the new pod:

```sh
kubectl -n starfleet-087-030-cap rollout restart deployment/edge
kubectl -n starfleet-087-030-cap rollout status deployment/edge --timeout=180s
```

## Step 5: read both clients from the logs (checks `dns-denial-logged` and `audit-report-clients`)

Once the Corefile is reloaded, the CoreDNS log shows a line for each denied answer. Each line starts with the client address and port:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=200 --prefix=false | grep NXDOMAIN
```

The address in those lines is the pod IP of `fetcher`. Now read the denied requests in the new proxy log:

```sh
kubectl -n starfleet-087-030-cap logs deployment/edge --tail=20 | grep 403
```

The client address in those lines is the pod IP of `drifter`, and the path is `/admin`. Compare both addresses with the pods:

```sh
FETCHER_IP=$(kubectl -n starfleet-087-030-cap get pods -l app=fetcher -o jsonpath='{.items[0].status.podIP}')
DRIFTER_IP=$(kubectl -n outpost-087-030-cap get pod drifter -o jsonpath='{.status.podIP}')
echo "$FETCHER_IP $DRIFTER_IP"
```

## Step 6: write the report (checks `audit-report-clients` and `audit-report-path`)

```sh
kubectl -n starfleet-087-030-cap create configmap audit-report \
  --from-literal=dns-client-ip="$FETCHER_IP" \
  --from-literal=http-denied-client-ip="$DRIFTER_IP" \
  --from-literal=http-denied-path=/admin
```

## Step 7: test the report

Put the report next to one line of each log:

```sh
kubectl -n starfleet-087-030-cap get configmap audit-report -o yaml
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=200 --prefix=false | grep NXDOMAIN | tail -n 1
kubectl -n starfleet-087-030-cap logs deployment/edge --tail=20 | grep 403 | tail -n 1
```

The DNS client, the HTTP client and the path in the report must be the ones in those lines.

## Step 8: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Do not add a plain `log` line next to the block, or use `class all`. Both log the successful queries too, and the audit tool must see only denied answers.
>
> Do not stop after `kubectl apply` on `edge-envoy`. Envoy keeps the old text format until the pod restarts.
>
> Do not restart the CoreDNS pods to speed up the reload. The task allows a restart of `edge` only.
