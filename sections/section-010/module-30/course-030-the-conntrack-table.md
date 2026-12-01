# The Conntrack Table

Kubernetes Services depend on connection tracking. Conntrack is the part of the Linux kernel that remembers every connection that passes through the node, so that address translation can send the answer packets back to the right client. The remembered connections live in the conntrack table, and the table has a fixed size. When it is full, the node drops packets while every other counter looks normal.

![Diagram: new flows enter the conntrack table until entries reach the limit, after which the kernel drops new packets while existing flows continue](images/conntrack-table.svg)

The drawing shows that a full table hurts only new flows: connections that already have an entry keep working, which makes the fault hard to spot.

To see how fast the table fills, look at what takes an entry.

## What fills the table

Each flow, such as a TCP connection or a UDP exchange, needs one entry. An entry stays until the connection ends and a timeout passes. A node that handles many short connections, for example many DNS lookups over UDP, can fill the table even when the byte rate is low.

When the table is full, the kernel drops new packets and writes the message `nf_conntrack: table full, dropping packet` to the kernel log. Clients see timeouts, and no error counter of the interface changes. The only reliable early signal is the fill level of the table itself.

## The metrics

node-exporter has a conntrack collector that is on by default. It publishes `node_nf_conntrack_entries`, the number of entries now, and `node_nf_conntrack_entries_limit`, the size of the table. Both are gauges. The collector needs the kernel module `nf_conntrack` to be loaded. If it is not loaded, the metrics do not exist.

The usage is `node_nf_conntrack_entries / node_nf_conntrack_entries_limit`. A value above 0.8 is a warning that the table will fill soon.

## Measuring conntrack usage in the playground

Read the usage of the table:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=node_nf_conntrack_entries / node_nf_conntrack_entries_limit'
```

If the result is empty, the conntrack collector is not active on the node of your playground, because the series do not exist. In that case run the query for each metric alone to see which one is missing. On a real node, the sysctl `net.netfilter.nf_conntrack_max` holds the same size as the limit metric.

You now know three saturation signals of a node: the interface queue, the TCP retransmissions and the conntrack table. The conntrack table fills with Service traffic, and the rules for that traffic come from one more component on every node.

## Common pitfalls

> [!WARNING]
> A full conntrack table drops packets silently. The byte rate, the error counters and the CPU can all look normal. Always put conntrack usage on the dashboard of a node that runs many short connections.
