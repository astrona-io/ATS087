---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Find The Busiest Pod From Network Metrics: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-01-01)"
```

## Step 1: Write the per-pod query

cAdvisor, the container metrics collector built into the kubelet, exposes `container_network_receive_bytes_total` for every pod. The metric is a counter, so `rate()` turns it into bytes per second. `sum by (pod)` joins the series of all interfaces of one pod.

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m]))'
```

Each element of `result` has a `pod` label and a `value`. The `fetcher` pod has by far the highest value, because it downloads a 2 MiB file in a loop.

## Step 2: Ask Prometheus for the highest series only

`topk(1, ...)` keeps the single highest series, so the answer is one pod name.

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=topk(1, sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m])))'
```

## Step 3: Save the report

The name of the metric for received drops is a fixed name from node-exporter: `node_network_receive_drop_total`. Save the query from step 1 and the pod name from step 2. Replace `<POD>` with the pod name that step 2 printed.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: network-report
  namespace: starfleet
data:
  busiest-receiver-pod: <POD>
  receive-drop-metric: node_network_receive_drop_total
  pod-receive-query: 'sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m]))'
```

Save this as `network-report.yaml` after you replace the placeholder, then apply it:

```sh
kubectl apply -f network-report.yaml
```

Submit with `astrona submit -c sections/section-010/module-01/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-010-01-01`.

## Common pitfalls

> [!WARNING]
> A pod name has a random suffix, so copy it from the query result instead of typing `fetcher`. If the result is empty, Prometheus has not scraped the kubelet twice yet: wait one minute and run the query again. `rate()` needs a range with at least two samples.
