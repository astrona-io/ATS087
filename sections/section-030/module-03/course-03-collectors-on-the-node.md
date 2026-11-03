---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Collectors On The Node

To keep logs beyond the node, a program must read the files and send them to a log store. The standard design is a collector that runs on every node. This part explains the design and the parts of its configuration.

## The DaemonSet pattern

A DaemonSet is a workload that runs one pod on every node. A log collector, such as Fluent Bit, runs as a DaemonSet. Its pod mounts the node directory `/var/log` with a `hostPath` volume, so it reads the log files of all pods on the node. It sends the lines to a back end, such as Loki, OpenSearch or a managed log service.

## Pipeline of a collector

A collector configuration has the same shape as a trace pipeline: inputs, filters and outputs. In Fluent Bit these are the sections `INPUT`, `FILTER` and `OUTPUT`.

- The `tail` input follows files, for example `/var/log/containers/*.log`. It remembers its position in a database file, so it continues after a restart.
- A parser turns the CRI line into fields. The `cri` parser splits time, stream and message.
- The `kubernetes` filter asks the API server for the labels and annotations of the pod and adds them to each record. The file name has the pod name and namespace, which is how it finds the pod.
- The output sends records to the store.

## Other patterns

A sidecar container in the pod can read an application log file and write it to its own standard output, for the case when the application writes to a file. An application can also send logs directly to the back end, but then a back end outage can slow the application.

## Try it

<!-- astrona:playground:renew -->

You can see the metadata that a collector uses in the file names. List the symbolic links of the node:

```sh
docker exec astro-ats-087-playground-030-03-control-plane ls /var/log/containers
```

Find the names that end in `-<container-id>.log` for `edge` and `fetcher`. The first part of each name is the pod name, the second is the namespace and the third is the container name. This is the information the `kubernetes` filter reads.

You now know how a collector gets from a file to a labelled record. The last part covers a different log: the audit log of the API server.

## Common pitfalls

> [!WARNING]
> A collector that has no position database starts at the beginning of every file after a restart and sends duplicates, or starts at the end and skips lines. Keep the position database on a `hostPath`. Also give the collector a read-only mount so that it cannot change the logs.
