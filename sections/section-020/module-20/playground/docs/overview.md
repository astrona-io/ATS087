# Overview: Locating Latency In A Request Path (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.37.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-020-02)"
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

- In the Jaeger UI tab, search the service `edge` with the minimum duration `900ms`.
- Compare the duration of a `/status/200` trace with a `/delay/1` trace and a `/delay/3` trace.
- In one slow trace, compare the start times and durations of the `edge` span and the `backend` span.
- Read the span tags of a slow trace and find the tag that holds the response code.
