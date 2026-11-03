---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Restore Missing Traces At The Gateway: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-cap)"
```

## Step 1: Confirm the symptom

Search Jaeger for traces of the service `edge` in the last 5 minutes. The list is empty, although requests arrive.

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/traces \
  --data-urlencode service=edge --data-urlencode lookback=5m --data-urlencode limit=5
```

The requests reach `edge`, so the proxy runs. Either the spans never leave the proxy, or the proxy never creates them. Read the tracing block of the proxy configuration.

```sh
kubectl -n starfleet get configmap edge-envoy -o jsonpath='{.data.envoy\.yaml}' | grep -B2 -A3 random_sampling
```

The setting `random_sampling` has the value 0. This is the percentage of requests that the proxy traces. At 0 percent, no request without a trace header is traced.

## Step 2: Set the sampling to 100 percent

Open the ConfigMap, change the value under `random_sampling` from `0` to `100`, and save.

```sh
kubectl -n starfleet edit configmap edge-envoy
```

## Step 3: Restart the proxy

Envoy reads this static configuration only when it starts, so the running pod keeps the old value. Restart the Deployment and wait for it.

```sh
kubectl -n starfleet rollout restart deployment/edge
kubectl -n starfleet rollout status deployment/edge
```

## Step 4: Check the new trace

Send a request without a trace header, wait a few seconds, then search Jaeger again.

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null http://edge.starfleet.svc.cluster.local:8080/status/200
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/traces \
  --data-urlencode service=edge --data-urlencode lookback=5m --data-urlencode limit=5
```

The trace lists the two services `edge` and `backend`. Submit with `astrona submit -c sections/section-020/capstone/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-020-cap`.

## Common pitfalls

> [!WARNING]
> Editing the ConfigMap is not enough: without the restart, the running proxy still samples 0 percent. Edit only the `random_sampling` of `edge`. The `backend-proxy` already samples 100 percent, and it follows the decision of its parent when a `traceparent` header arrives.
