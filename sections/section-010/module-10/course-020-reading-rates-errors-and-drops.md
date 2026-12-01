# Reading Rates, Errors And Drops

A raw counter tells you how much data an interface has moved since it started. A health check needs a different number: how much data moves now, and whether packets are lost. PromQL, the query language of Prometheus, gets you there in three steps: it turns a counter into a rate, groups the rates by the thing you care about, and compares the lost packets with all packets.

## From a counter to a rate

A query that names a metric returns its latest value, which is an instant vector. A query with a range in square brackets, such as `[2m]`, returns the samples of the last two minutes, which is a range vector.

The function `rate()` takes a range vector of a counter and returns the average increase per second over that range. It also handles counter resets: when the value falls, `rate()` treats it as a restart and continues from zero. For network bytes the result is bytes per second.

The range must hold at least two samples. The scrape interval in this playground is 15 seconds, so `[2m]` holds about eight samples. A common rule is a range of at least four scrape intervals. A short range reacts fast but is noisy. A long range is smooth but hides a short spike.

```promql
rate(node_network_receive_bytes_total[2m])
```

The query returns one series for each interface, with a value in bytes per second. Multiply by 8 to get bits per second, which is the unit of link speeds.

![Diagram: a byte counter grows over time, and rate() divides the growth inside the range window by the length of the window](images/counter-to-rate.svg)

The drawing shows why the window matters: `rate()` only sees the samples inside the brackets, and it skips over the reset to zero.

One series per interface is often too much detail, so the next step is to join series.

## Aggregating and ranking

A pod can have more than one interface, and a node has many. `sum by (pod)` adds the values of all series that share the same `pod` label and drops all other labels. A matcher in braces, such as `{namespace="starfleet"}`, selects series by label before the function runs.

```promql
sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m]))
```

The function `topk(1, ...)` keeps only the series with the highest value. Together they answer the question "which pod receives the most data".

```promql
topk(1, sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m])))
```

A rate shows how much data moves. Lost packets need their own counters.

## Errors and drops

Two kinds of loss show up in the counters, and they have different causes.

- An error is a packet that the interface received or sent with a fault, such as a wrong checksum or a frame that is too long. Errors point to a problem on the link or on the driver.
- A drop is a packet that was received but discarded before it reached a program, usually because a queue was full or because no program wanted the packet. Drops point to overload or to a rule that discards packets.

On a healthy interface both counters stay at zero or grow very slowly. A rate above zero that lasts is the signal. Compare the loss with the traffic: a rate of 5 drops per second on an interface that receives 100,000 packets per second is small, and the same 5 drops on an interface with 50 packets per second is not.

```promql
rate(node_network_receive_drop_total[5m]) / rate(node_network_receive_packets_total[5m])
```

The result is the share of received packets that were dropped. If the interface receives no packets in the range, the division returns no value.

## Ranking pods and reading losses in the playground

Run the queries from the `shuttle` pod. The cluster has a `fetcher` pod that downloads a 2 MiB file in a loop, so the receive rate is not zero.

Compute the receive rate of every pod in the namespace:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m]))'
```

The result has one value for each pod. The `fetcher` pod receives the file, so its value is the highest. The `files` pod sends the file and only receives small requests. Check that with the transmit counter:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum by (pod) (rate(container_network_transmit_bytes_total{namespace="starfleet"}[2m]))'
```

Now the order is reversed: the `files` pod has the highest transmit rate. Ask for the highest receiver directly:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=topk(1, sum by (pod) (rate(container_network_receive_bytes_total{namespace="starfleet"}[2m])))'
```

Last, look at the loss counters of the node:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=rate(node_network_receive_drop_total[5m])'
```

Read the values for each device. On a quiet test cluster they are normally zero. You now have the method for a network health check: take the counter, compute the rate, group by the thing you care about and compare loss with traffic. What is still missing is a way to be told when a value becomes bad, which needs rules and alerts.

## Common pitfalls

> [!WARNING]
> Do not graph or alert on a raw `_total` counter. Always wrap it in `rate()`. Do not put `rate()` around a gauge, and do not put a range shorter than two scrape intervals into it, because it then returns no data. `sum by (pod)` removes every label that is not listed, so write the labels you still need into `by (...)`.
