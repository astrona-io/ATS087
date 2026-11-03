---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# The Corefile And The Log Plugin

Before you change how CoreDNS logs, you need to know how CoreDNS is configured. Its whole behaviour is a list of plugins in one file, and logging is one plugin in that list. This part explains the file, the plugin and every field of a log line.

## The Corefile

CoreDNS reads its configuration from a file called the Corefile. In Kubernetes the file is stored in the ConfigMap `coredns` in `kube-system`, under the key `Corefile`, and mounted into the CoreDNS pods. The file is made of server blocks. A server block starts with the zones it serves and the port, such as `.:53`, which means every zone on port 53, and holds a list of plugin names in braces. The order in which plugins run is fixed inside CoreDNS and does not depend on the order in the file.

A typical cluster Corefile has these plugins in its block: `errors` logs failures, `health` and `ready` answer the probes of the kubelet, `kubernetes` answers names of Services and pods, `prometheus` exposes metrics on port 9153, `forward` sends other names to the upstream resolver, `cache` caches answers, `loop` detects forwarding loops and `reload` watches the Corefile for changes.

## The log plugin

Adding the word `log` on its own line in the server block turns on query logging. The plugin writes one line to the standard output of the CoreDNS pod for each query that it handles. Kubernetes keeps the standard output of a container, so you read it with `kubectl logs`.

The default format of a line is:

```text
{remote}:{port} - {>id} "{type} {class} {name} {proto} {size} {>do} {>bufsize}" {rcode} {>rflags} {rsize} {duration}
```

The fields mean:

- `{remote}` and `{port}`: the address and the source port of the client. For a query from a pod, this is the IP address of the pod.
- `{>id}`: the query ID that the client chose.
- `{type}`, `{class}` and `{name}`: the record type such as A or AAAA, the class IN and the name that was asked for, with a trailing dot.
- `{proto}` and `{size}`: the transport protocol and the size of the query.
- `{rcode}`: the response code, such as NOERROR, NXDOMAIN or SERVFAIL.
- `{rsize}` and `{duration}`: the size of the answer and the time CoreDNS needed.

The client address is the key to an audit: it ties a failing name to the pod that asked for it. The address of a pod is stable only for the life of that pod, so the audit must also record the time.

```mermaid
flowchart LR
  F["fetcher pod"] -->|"query nosuch"| C["CoreDNS log plugin"]
  C -->|"one line per query"| O["pod standard output"]
  O --> K["kubectl logs"]
```

The diagram shows that the log plugin writes to the standard output, from where `kubectl logs` reads it.

## The reload plugin

The `reload` plugin checks the Corefile at an interval and reloads it when the checksum changes. The default interval is 30 seconds, and the plugin adds a random jitter of up to a third of the interval, so a change does not reach every pod at the same time. A ConfigMap that is mounted into a pod also updates after a delay of up to about a minute. The total time between your edit and the first log line can be about two minutes. CoreDNS keeps the old configuration if the new Corefile has an error.

## Try it

Read the current Corefile and the state of the logs before you change anything.

<!-- astrona:playground:renew -->

Show the Corefile:

```sh
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'
```

Find the server block and check whether it already contains `log`. Look at the logs of the CoreDNS pods:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=20
```

Without the `log` plugin, you should see only start-up messages and no query lines. To enable it, edit the ConfigMap:

```sh
kubectl -n kube-system edit configmap coredns
```

Add the line `log` inside the server block, on its own line, for example after `errors`. Save the file. Wait about two minutes and read the logs again:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=20
```

Query lines appear for the lookups of `fetcher`. Search for the failing name:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=200 | grep NXDOMAIN
```

Each matching line shows the address of the client, the name with a trailing dot and the code NXDOMAIN. You can now turn on query logging and read the lines. A line for every query is a lot of data, so the next step is to select what is written.

## Common pitfalls

> [!WARNING]
> The `reload` delay is real. If you read the logs a few seconds after the edit and see nothing, the change has not arrived yet. A syntax error in the Corefile does not stop CoreDNS, but the new file is not used, so always check the logs of the pods for a reload error. Logging every query on a busy cluster produces a large volume, and the log lines contain the names that applications look up, which can be sensitive.
