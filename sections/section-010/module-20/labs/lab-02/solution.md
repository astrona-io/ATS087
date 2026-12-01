# Record The Receive Rate Of Each Pod — Solution

You solve this lab with a recording rule, a reload of Prometheus and one ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

```sh
kubectl -n monitoring-087-010-02-02 get configmap prometheus-rules -o yaml
kubectl -n starfleet-087-010-02-02 get pods
```

The rule file has one group, `starfleet-baseline`. The pods `files`, `fetcher` and `shuttle` run in `starfleet-087-010-02-02`.

## Step 2: add the recording rule (checks `recording-rule-loaded` and `recorded-series-has-fetcher`)

A recording rule stores the result of an expression as a new metric at every evaluation, every 15 seconds here. The name `pod:network_receive_bytes:rate1m` follows the convention `level:metric:operations`. Keep the existing group, because the ConfigMap replaces the whole rule file.

Save this as `configmap-prometheus-rules.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-rules
  namespace: monitoring-087-010-02-02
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
        expr: sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet-087-010-02-02"}[1m]))
```

Apply it:

```sh
kubectl apply -f configmap-prometheus-rules.yaml
```

## Step 3: reload Prometheus (check `recording-rule-loaded`)

The kubelet copies a changed ConfigMap into the pod volume after a short delay, usually under a minute. Prometheus reads its rule files only when it starts or reloads. Send the reload request from `shuttle`:

```sh
kubectl -n starfleet-087-010-02-02 exec shuttle -- curl -s -X POST http://prometheus.monitoring-087-010-02-02.svc.cluster.local:9090/-/reload
```

Then list the loaded rules:

```sh
kubectl -n starfleet-087-010-02-02 exec shuttle -- curl -s http://prometheus.monitoring-087-010-02-02.svc.cluster.local:9090/api/v1/rules
```

The **Prometheus** browser tab shows the same list on its **Alerts** and **Rules** pages. If the new rule is missing, the volume has not updated yet: wait 30 seconds and send the reload request again.

## Step 4: read the busiest pod from the recorded metric (checks `recorded-series-has-fetcher` and `busiest-pod-recorded`)

The new metric needs one evaluation before it has a value:

```sh
kubectl -n starfleet-087-010-02-02 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-02-02.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=topk(1, pod:network_receive_bytes:rate1m)'
```

The `pod` label of the answer is the busiest receiver: the `fetcher` pod with its random suffix.

## Step 5: write the baseline (checks `busiest-pod-recorded` and `node-drop-query-works`)

node-exporter counts the received packets that the kernel dropped in `node_network_receive_drop_total`, one series per network device. `rate()` turns the counter into packets per second. Replace `<POD>` with the pod name from step 4:

```sh
kubectl -n starfleet-087-010-02-02 create configmap network-baseline \
  --from-literal=busiest-receiver-pod=<POD> \
  --from-literal=node-drop-query='rate(node_network_receive_drop_total[5m])'
```

## Step 6: test the baseline

Run the saved node query:

```sh
kubectl -n starfleet-087-010-02-02 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-02-02.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=rate(node_network_receive_drop_total[5m])'
```

The answer has one series per device, each with a `device` label.

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Read the busiest pod from `pod:network_receive_bytes:rate1m`, not from the raw counter; the check compares it with the recorded metric.
>
> A recording rule without the `namespace` filter also records the pods of other namespaces, and fails the check.
>
> A changed ConfigMap alone does not change what Prometheus evaluates; it must reload. The rule file must still contain the group `starfleet-baseline`.
