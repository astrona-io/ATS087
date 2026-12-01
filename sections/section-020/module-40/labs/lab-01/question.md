---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Follow A Trace Context Through Two Proxies

Solve this question on: `terminal`

The Envoy proxy `edge` in `starfleet` starts a trace for each request and `backend-proxy` continues it. The platform team wants to prove that a context sent by a client stays in the same trace through both proxies.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-04-01)"
```

From the pod `shuttle`, send one request to `http://edge.starfleet.svc.cluster.local:8080/status/200` with the header `traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01`.

Then create the ConfigMap `propagation-report` in the namespace `starfleet` with these keys:

1. `trace-id`: the trace ID that you sent.
2. `client-parent-span-id`: the parent span ID that you sent.
3. `trace-flags`: the flags field of the header.

Jaeger must hold the trace with that ID, and at least two spans of it must belong to different services.
