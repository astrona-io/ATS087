# Overview: Spans And Trace Context (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.37.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-020-01)"
```

The playground also opens the Jaeger UI, the web page of Jaeger, in a browser tab. It searches and shows the same traces as the Jaeger query API.

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `jaeger` and Service `jaeger` (ports 4317 and 16686) | Jaeger stores spans (OTLP on 4317) and answers queries on 16686 |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy that starts the trace and forwards to `backend-proxy` |
| `starfleet` | Deployment `backend-proxy` and Service `backend-proxy` | A second Envoy proxy that forwards to `probe` |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) with the paths `/status/{code}` and `/delay/{seconds}` |
| `starfleet` | Deployment `caller` | Sends `/status/200`, `/delay/1` and `/delay/3` through `edge` in a loop |
| `starfleet` | Pod `shuttle` | A client pod with `curl` |

## Practice tasks

- Send `curl -s -o /dev/null http://edge.starfleet.svc.cluster.local:8080/status/200` from `shuttle` and find its trace under the service `edge` in the Jaeger UI tab.
- Send a request with your own header `traceparent: 00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01` and fetch the trace by the ID in the header with `curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/v3/traces/0af7651916cd43dd8448eb211c80319c`.
- Compare the `parentSpanId` of the `edge` span with the span ID that you sent, and the parent of the `backend` span with the ID of the `edge` span.
- Send a request with a malformed `traceparent` header and see that a new trace ID is created.
