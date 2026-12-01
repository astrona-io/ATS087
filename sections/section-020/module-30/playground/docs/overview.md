# Overview: OpenTelemetry Collector Pipelines (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.37.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-020-03)"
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

- Print the configuration of Jaeger with `kubectl -n monitoring get configmap jaeger-config -o jsonpath='{.data.config\.yaml}'` and name its receivers, exporters and pipeline.
- Find the OTLP ports in the `receivers` block and match them to the Service ports of `jaeger`.
- List the services with `curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/v3/services` from `shuttle`.
- Write down where a `batch` processor would go in the `traces` pipeline.
