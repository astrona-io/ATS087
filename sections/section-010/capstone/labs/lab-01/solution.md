---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Network Health Metrics Capstone: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-cap)"
```

## Step 1: Add the recording rule

A recording rule stores the result of an expression as a new metric at every evaluation. The name `pod:network_receive_bytes:rate1m` follows the convention `level:metric:operations`. Save this as `prometheus-rules.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-rules
  namespace: monitoring
data:
  starfleet.yml: |
    groups:
    - name: starfleet-baseline
      rules:
      - record: job:up:count
        expr: count by (job) (up)
    - name: network-baseline
      rules:
      - record: pod:network_receive_bytes:rate1m
        expr: sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[1m]))
```

Apply it:

```sh
kubectl apply -f prometheus-rules.yaml
```

## Step 2: Reload Prometheus

The kubelet updates the mounted ConfigMap after a short delay, so wait about a minute. Then send the reload request:

```sh
kubectl -n starfleet exec shuttle -- curl -s -X POST http://prometheus.monitoring.svc.cluster.local:9090/-/reload
```

Check the rule list. The rule must have `"health":"ok"`:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://prometheus.monitoring.svc.cluster.local:9090/api/v1/rules
```

## Step 3: Read the busiest pod from the recorded metric

Prometheus evaluates rules every 15 seconds, so the new metric needs one evaluation before it has a value.

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=topk(1, pod:network_receive_bytes:rate1m)'
```

The `pod` label of the result is the busiest receiver. It is the `fetcher` pod, with its random suffix.

## Step 4: Save the baseline

Replace `<POD>` with the pod name from step 3 and save this as `network-baseline.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: network-baseline
  namespace: starfleet
data:
  busiest-receiver-pod: <POD>
  node-drop-query: 'rate(node_network_receive_drop_total[5m])'
```

Apply it:

```sh
kubectl apply -f network-baseline.yaml
```

Submit with `astrona submit -c sections/section-010/capstone/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-010-cap`.

## Common pitfalls

> [!WARNING]
> A recording rule has no history. The metric exists only from the first evaluation after the reload, so a query right after the reload can return nothing. If the rule is missing from `/api/v1/rules`, the ConfigMap volume has not updated yet: wait and reload again.
