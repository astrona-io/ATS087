# Find The Busiest Pod From Network Metrics — Solution

You solve this lab with Prometheus queries and one ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Check that Prometheus and the workloads run, and that the report does not exist yet:

```sh
kubectl -n monitoring-087-010-01-01 get pods
kubectl -n starfleet-087-010-01-01 get pods
kubectl -n starfleet-087-010-01-01 get configmap
```

You can send queries in the **Prometheus** browser tab or from the `shuttle` pod, which has `curl`. This guide uses `shuttle`, so you see the same JSON answer as the grader.

## Step 2: write the per-pod receive query (check `receive-query-works`)

cAdvisor, the container metrics collector inside the kubelet, exposes `container_network_receive_bytes_total` for every pod. The metric is a counter, a number that only grows, so `rate()` turns it into bytes per second. `sum by (pod)` adds up the interfaces of one pod, and the `namespace` label limits the query to `starfleet-087-010-01-01`:

```sh
kubectl -n starfleet-087-010-01-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-01-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet-087-010-01-01"}[2m]))'
```

Each element of `result` has a `pod` label and a `value`. This query is the value of the key `pod-receive-query`.

## Step 3: find the busiest receiver (check `busiest-receiver-recorded`)

`topk(1, ...)` keeps only the series with the highest value, so the answer is one pod name:

```sh
kubectl -n starfleet-087-010-01-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-01-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=topk(1, sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet-087-010-01-01"}[2m])))'
```

The `pod` label of the answer is the busiest receiver. It is the `fetcher` pod with its random suffix, because it downloads a 2 MiB file in a loop.

## Step 4: name the drop counter (check `drop-metric-recorded`)

node-exporter names its counter of received packets that the kernel dropped `node_network_receive_drop_total`, with one series per network device. Write the report with the pod name from step 3 in place of `<POD>`:

```sh
kubectl -n starfleet-087-010-01-01 create configmap network-report \
  --from-literal=busiest-receiver-pod=<POD> \
  --from-literal=receive-drop-metric=node_network_receive_drop_total \
  --from-literal=pod-receive-query='sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet-087-010-01-01"}[2m]))'
```

## Step 5: test the report

Read the report back and run the saved query once more:

```sh
kubectl -n starfleet-087-010-01-01 get configmap network-report -o yaml
```

The three keys must hold the pod name, `node_network_receive_drop_total` and the query from step 2.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Copy the pod name with its random suffix from the query answer; `fetcher` alone is not a pod name.
>
> If the query answer is empty, Prometheus has not scraped the kubelet twice yet. `rate()` needs at least two samples in its range, so wait a minute and query again.
>
> A query without the `namespace` filter returns pods of other namespaces, such as Prometheus itself, and fails the check.
