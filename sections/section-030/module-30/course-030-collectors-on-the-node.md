# Collectors On The Node

Log files on a node disappear with the pod, with rotation or with the node itself. To keep them, a program must read the files and send the lines to a log store before that happens. The usual design is a collector that runs on every node.

On this page, you learn how a node collector is deployed, how its configuration turns a file line into a labelled record, and where the labels come from.

## The DaemonSet pattern

A DaemonSet is a workload that runs one pod on every node. A log collector such as Fluent Bit runs as a DaemonSet. Its pod mounts the node directory `/var/log` with a `hostPath` volume, a volume that points at a directory of the node. Through that mount, it reads the log files of all pods on its node. It then sends the lines to a back end, such as Loki, OpenSearch or a managed log service.

## The pipeline of a collector

A collector configuration has three kinds of steps: inputs, filters and outputs. In Fluent Bit, these are the sections `INPUT`, `FILTER` and `OUTPUT`. A typical node collector uses these steps:

- The `tail` input follows files, for example `/var/log/containers/*.log`. It stores its position in each file in a database file, so after a restart it continues where it stopped.
- A parser splits each line into fields. The `cri` parser splits the CRI line into the time, the stream and the message.
- The `kubernetes` filter adds the labels and annotations of the pod to each record. It reads the pod name and namespace from the file name and asks the API server for the rest.
- The output sends the records to the store.

## Other patterns

Some applications write their log to a file inside the container, not to standard output. For them, a sidecar container in the same pod can read that file and write it to its own standard output, where the node collector picks it up. An application can also send its log straight to the back end, but then an outage of the back end can slow down the application.

## The metadata in the file names

You can see the metadata that a collector uses in the file names on the node. List the symbolic links in `/var/log/containers`:

```sh
docker exec astro-ats-087-playground-030-03-control-plane ls /var/log/containers
```

Find the names for `edge` and `fetcher`, which end in `-<container-id>.log`. The first part of each name is the pod name, the second is the namespace and the third is the container name. This is what the `kubernetes` filter reads to find the pod.

You now know how a collector gets from a file on the node to a labelled record in a store. All the logs so far record what applications do. The changes that people and programs make to the cluster itself leave a different record.

## Common pitfalls

> [!WARNING]
> A collector without a position database either starts at the beginning of every file after a restart and sends duplicates, or starts at the end and skips lines. Keep the position database on a `hostPath`. Mount `/var/log` read-only in the collector, so that it cannot change the logs it ships.
