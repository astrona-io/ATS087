# Overview: Context Propagation Through Applications And Proxies (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.35.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-020-04)"
```

The playground also opens the Jaeger UI, the web page of Jaeger, in a browser tab. It searches and shows the same traces as the Jaeger query API.

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `jaeger` and Service `jaeger` (ports 4317, 4318 and 16686) | Jaeger v2 stores spans. It receives OTLP on 4317 and 4318 and answers queries on 16686 |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy that starts the trace and forwards to `backend-proxy` |
| `starfleet` | Deployment `backend-proxy` | A second Envoy proxy that forwards to `probe` |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) with the paths `/status/{code}` and `/delay/{seconds}` |
| `starfleet` | Deployment `caller` and Pod `shuttle` | `caller` sends requests through `edge` in a loop. `shuttle` has `curl` |

## Practice tasks

- Send `curl -s -o /dev/null -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' http://edge.starfleet.svc.cluster.local:8080/status/200` from `shuttle` and fetch the trace by its ID.
- Send the same request with the flags `00` instead of `01` and check whether a trace is stored.
- Send a request with a `tracestate` header and look for the value in the span tags.
- Send a request with a malformed `traceparent` header and compare the new trace ID.
