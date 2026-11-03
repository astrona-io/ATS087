---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Restore Missing Traces At The Gateway

Solve this question on: `terminal`

Users send requests through the Envoy proxy `edge` in `starfleet`, and `edge` forwards them to `backend-proxy` and then to the web server `probe`. Both proxies report spans to Jaeger in the namespace `monitoring`. The on-call engineer reports that Jaeger shows no new traces for the service `edge`, although the pod `caller` sends requests every few seconds and they succeed. Find the cause and fix it.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-cap)"
```

The Jaeger query API listens at `http://jaeger.monitoring.svc.cluster.local:16686`, and the pod `shuttle` in `starfleet` has `curl`. The Envoy configuration of `edge` is in the ConfigMap `edge-envoy`.

Fix the configuration so that the proxy `edge` traces every request it handles, and make the running proxy use it. After the fix, a request without any trace header must create a trace in Jaeger. That trace must contain spans from both proxies, `edge` and `backend`.

Do not change the Jaeger Deployment, the proxy `backend-proxy` or the pod `caller`. The checks use `jq`, so install it on your machine.
