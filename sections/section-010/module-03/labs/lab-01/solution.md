---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Record The Saturation Signals Of A Node: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-010-03-01)"
```

## Step 1: Find the metric names and write the query

The size of the conntrack table is the metric `node_nf_conntrack_entries_limit`. The retransmission ratio uses two counters of the netstat collector.

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])'
```

## Step 2: Count the targets that are up

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=count(up == 1)'
```

The number is in the `value` field of the result. Replace `<COUNT>` below with it.

## Step 3: Save the report

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: saturation-report
  namespace: starfleet
data:
  conntrack-limit-metric: node_nf_conntrack_entries_limit
  retransmission-query: 'rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])'
  targets-up: '<COUNT>'
```

Save this as `saturation-report.yaml` after you replace the placeholder, then apply it:

```sh
kubectl apply -f saturation-report.yaml
```

Submit with `astrona submit -c sections/section-010/module-03/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-010-03-01`.

## Common pitfalls

> [!WARNING]
> Write `targets-up` as a quoted string, because a ConfigMap value must be a string. Count the value of `up` that is 1, not all `up` series.
