# TCP Retransmissions And Segment Counters

An interface counter shows packets that left or arrived. It does not show whether the other side received them. TCP (Transmission Control Protocol) does. When a segment is not acknowledged in time, TCP sends it again, and the kernel counts that as a retransmission. node-exporter publishes these counters, and a ratio of two of them shows how healthy the path from a node to its peers is.

## The counters

The kernel keeps TCP counters in `/proc/net/snmp` and `/proc/net/netstat`. The netstat collector of node-exporter publishes a selected set of them with the prefix `node_netstat_`. Three matter here:

- `node_netstat_Tcp_OutSegs`: segments sent.
- `node_netstat_Tcp_RetransSegs`: segments sent again.
- `node_netstat_Tcp_CurrEstab`: connections in the ESTABLISHED state now. This one is a gauge.

The raw number of retransmissions means little without the number of segments sent.

## The retransmission ratio

A few retransmissions are normal on every network. What matters is the share of retransmitted segments among all segments sent. The ratio is `rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])`. A ratio that stays near zero means a healthy path. A ratio that grows means that packets are lost or delayed between the node and its peers: a full queue, a faulty link or an overloaded receiver.

Retransmissions cost latency. TCP waits for a timeout before it sends again, so one lost segment can add tens or hundreds of milliseconds to a request.

## Measuring retransmissions in the playground

Compute the retransmission ratio of the node:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=rate(node_netstat_Tcp_RetransSegs[5m]) / rate(node_netstat_Tcp_OutSegs[5m])'
```

Then read how many connections are established:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=node_netstat_Tcp_CurrEstab'
```

The first query returns a ratio, which is a number between 0 and 1. In a healthy playground it is small. The second query returns a gauge, so you read its value directly without `rate()`.

The counters of TCP show loss on the path. A different resource can also drop packets without any loss on the link: the connection tracking table of the node.

## Common pitfalls

> [!WARNING]
> Divide two rates that use the same range. A ratio of `rate(...[5m]) / rate(...[1m])` has no meaning. Also do not alert on one retransmission: use a ratio over several minutes, because small bursts are normal.
