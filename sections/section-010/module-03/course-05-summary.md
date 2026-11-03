---
draft: true
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Summary

The USE method checks every resource for utilization, saturation and errors. For a network interface, utilization is the byte rate divided by the link speed, saturation shows as drops and queues, and errors are the faulty-packet counters. A full link and a faulty link need different fixes, so the three signals are read separately.

TCP counters show loss above the interface. The ratio of retransmitted segments to sent segments rises when packets are lost or delayed, and every retransmission adds latency. The conntrack table is a different limit: when its entries reach the limit, the kernel drops new packets without any interface error. The ratio of entries to limit is the warning signal.

kube-proxy publishes metrics about its own rule programming, such as the duration of a synchronization and the time to program a change. Its metrics endpoint listens on the loopback address by default, so a scrape from Prometheus needs a changed bind address.

- Link speed in `node_network_speed_bytes` is in bytes per second.
- Retransmission ratio is `RetransSegs` divided by `OutSegs`, both as rates.
- Conntrack usage is `node_nf_conntrack_entries` divided by `node_nf_conntrack_entries_limit`.
- The default kube-proxy metrics port is 10249.

<!-- astrona:playground:destroy -->
