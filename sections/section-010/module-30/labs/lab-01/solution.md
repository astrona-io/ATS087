# Record The Saturation Signals Of A Node — Solution

You solve this lab with Prometheus queries and one ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Check that Prometheus runs and that the report does not exist yet:

```sh
kubectl -n monitoring-087-010-03-01 get pods
kubectl -n starfleet-087-010-03-01 get configmap
```

You can send queries in the **Prometheus** browser tab or from the `shuttle` pod. This guide uses `shuttle`.

## Step 2: find the conntrack metrics (check `conntrack-limit-metric-recorded`)

The conntrack table is the kernel table of tracked connections that Service address translation needs. node-exporter publishes its current size as `node_nf_conntrack_entries` and its maximum size as `node_nf_conntrack_entries_limit`. When the table is full, the kernel drops new connections. Compare the two:

```sh
kubectl -n starfleet-087-010-03-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-03-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=node_nf_conntrack_entries / node_nf_conntrack_entries_limit'
```

The value is the share of the table in use. The size of the table is `node_nf_conntrack_entries_limit`.

## Step 3: write the retransmission ratio (check `retransmission-query-works`)

A TCP retransmission is a segment that the sender sends again because no acknowledgement came back. node-exporter reads the kernel counters `Tcp_RetransSegs` and `Tcp_OutSegs`. Divide the two rates:

```sh
kubectl -n starfleet-087-010-03-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-03-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])'
```

The answer has one series per node, with a small value close to 0 on a healthy network.

## Step 4: count the targets that are up (check `targets-up-recorded`)

Prometheus sets the metric `up` to 1 for each target it scraped successfully and to 0 for each target it could not scrape:

```sh
kubectl -n starfleet-087-010-03-01 exec shuttle -- curl -s -G http://prometheus.monitoring-087-010-03-01.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=count(up == 1)'
```

The second element of `value` is the number. The **Status** and **Target health** page of the **Prometheus** tab shows the same targets. Right after the start, some targets may not be scraped yet: wait until every target on that page shows **UP**, then run the query again and use that number.

## Step 5: write the report

Replace `<COUNT>` with the number from step 4:

```sh
kubectl -n starfleet-087-010-03-01 create configmap saturation-report \
  --from-literal=conntrack-limit-metric=node_nf_conntrack_entries_limit \
  --from-literal=retransmission-query='rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])' \
  --from-literal=targets-up=<COUNT>
```

## Step 6: test the report

```sh
kubectl -n starfleet-087-010-03-01 get configmap saturation-report -o yaml
```

The three keys must hold the metric name, the query and the number.

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> `node_nf_conntrack_entries` is the current number of entries, not the size of the table.
>
> Divide the retransmitted segments by the sent segments, not the other way round, and take the rate of both counters: a ratio of raw counters shows the history since the node started.
>
> `targets-up` is a plain number such as `4`, without text around it.
