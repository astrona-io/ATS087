# The USE Method For A Network Interface

A slow network often has no error at all. The link is simply full, and packets wait in a queue. The USE method gives a fixed checklist for every resource: utilization, saturation and errors. Applied to one node interface, it tells a full link apart from a faulty one, which need very different fixes.

![Diagram: the USE method for a node interface, with utilization as byte rate divided by link speed, saturation as drops and a queue, and errors as faulty packets](images/use-method.svg)

The drawing puts the three questions next to the metrics that answer them for one interface.

The first question is how busy the interface is.

## Utilization

Utilization is the share of the capacity that is in use. For a network interface, the capacity is the link speed and the use is the byte rate. node-exporter publishes the link speed in bytes per second as `node_network_speed_bytes`, read from the interface driver. Some virtual interfaces report no speed, so a series can be missing.

The byte rate comes from the counter `node_network_receive_bytes_total`. Dividing the rate by the speed gives a value between 0 and 1. A value near 1 means the link is full, and a full link makes packets wait.

## Saturation

Saturation means that work is waiting. On a Linux interface, the sign is dropped packets and a growing transmit queue. The metric `node_network_transmit_queue_length` shows the configured queue length of the interface, and `node_network_receive_drop_total` and `node_network_transmit_drop_total` count the packets that the kernel dropped. A drop rate above zero while utilization is high points to saturation. Drops can also come from a fault rather than from load, and the third question separates the two.

## Errors

Errors are packets that the interface marked as faulty: `node_network_receive_errs_total` and `node_network_transmit_errs_total`. A growing error rate with low utilization points to a faulty cable, driver or virtual device, not to a full link.

## Measuring utilization in the playground

Read the link speed of every interface:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=node_network_speed_bytes'
```

Then read the receive rate per interface over two minutes:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=rate(node_network_receive_bytes_total[2m])'
```

Compare the two results for the same `device` label. The rate divided by the speed is the utilization. If an interface has no speed series, you cannot compute its utilization this way.

You can now say for one interface whether it is busy, whether packets wait and whether packets fail. What the interface cannot show is a problem that happens above it, inside TCP.

## Common pitfalls

> [!WARNING]
> `node_network_speed_bytes` is bytes per second, not bits per second. A value of 125000000 is a 1 Gbit/s link. Do not compare it with a rate in bits. Loopback and virtual interfaces can report no speed or a speed that has no meaning.
