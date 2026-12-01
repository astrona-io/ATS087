# The Corefile And The Log Plugin

When an application cannot reach a Service, one of the first questions is whether its DNS lookup worked. CoreDNS can answer that question for every lookup, but only if you tell it to write a query log. Before you change how CoreDNS logs, you need to know how CoreDNS is configured.

On this page, you read the configuration file of CoreDNS, turn on the query log and learn what each field of a log line means.

## The Corefile

CoreDNS reads its whole configuration from one file, the Corefile. In a Kubernetes cluster, the file is stored in the ConfigMap `coredns` in the `kube-system` namespace, under the key `Corefile`. The CoreDNS pods mount that ConfigMap as a file.

The Corefile is made of server blocks. A server block starts with the zones it serves and a port, for example `.:53`. Here `.` means every zone, and `53` is the DNS port. After that comes a list of plugins in braces. Each plugin adds one feature to CoreDNS.

A typical cluster Corefile has these plugins in its server block:

- `errors` writes errors to the log.
- `health` and `ready` answer the health and readiness probes of the kubelet.
- `kubernetes` answers names of Services and pods in the cluster.
- `prometheus` serves metrics on port 9153.
- `forward` sends all other names to the upstream DNS server.
- `cache` keeps answers for a short time.
- `loop` detects forwarding loops.
- `reload` watches the Corefile for changes.

The order of the plugins in the file does not matter. CoreDNS runs its plugins in a fixed order that is built into the program. So you can add a plugin anywhere in the block.

Start by reading the Corefile of your playground:

```sh
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'
```

Find the server block that starts with `.:53` and check whether it contains a line with only the word `log`. In a new cluster, it does not. You can confirm this in the logs of the CoreDNS pods:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=20
```

Without the `log` plugin, you see only start-up messages and no line for each query. The lookups still happen, but nothing records them.

## The log plugin

The `log` plugin turns on the query log. When you add the word `log` on its own line in the server block, CoreDNS writes one line for each query it handles. It writes the line to its standard output.

The container runtime on the node stores the standard output of every container in a file. The kubelet, the agent that runs pods on a node, reads that file when you run `kubectl logs`. So the query log needs no extra storage or tools to read.

![Diagram: how a DNS query reaches the CoreDNS log](images/coredns-query-log.svg)

The drawing shows the `fetcher` pod asking CoreDNS for the name `nosuch`, CoreDNS answering `NXDOMAIN`, and the `log` plugin writing one line that `kubectl logs` later reads.

The default format of a log line is:

```text
{remote}:{port} - {>id} "{type} {class} {name} {proto} {size} {>do} {>bufsize}" {rcode} {>rflags} {rsize} {duration}
```

Each word in braces is a field that CoreDNS fills in. These are the fields:

- `{remote}` and `{port}`: the IP address and the source port of the client. For a query from a pod, this is the IP address of the pod.
- `{>id}`: the query ID that the client chose.
- `{type}`, `{class}` and `{name}`: the record type, such as `A` or `AAAA`, the class `IN`, and the name that was asked for. The name ends with a dot.
- `{proto}` and `{size}`: the transport protocol (`udp` or `tcp`) and the size of the query in bytes.
- `{>do}` and `{>bufsize}`: two settings of the query for DNS Security Extensions (DNSSEC) and the buffer size of the client.
- `{rcode}`: the response code, such as `NOERROR`, `NXDOMAIN` or `SERVFAIL`.
- `{>rflags}`, `{rsize}` and `{duration}`: the flags of the answer, its size and the time CoreDNS needed to answer.

![Diagram: the fields of a CoreDNS query log line](images/coredns-log-line-fields.svg)

The drawing groups the fields by the audit question they answer: who asked, what was asked, and what the result was.

The client address is the most important field for an audit. It ties a failed name to the pod that asked for it. But a pod keeps its IP address only while it exists. After the pod is deleted, a new pod can get the same address. So an audit must always record the time of the line together with the address.

## The reload plugin

You change the Corefile by editing the ConfigMap. CoreDNS does not need a restart for that, because the `reload` plugin does the work. It checks the Corefile at a fixed interval and loads it again when its checksum changes.

The default interval is 30 seconds. The plugin adds a random extra wait of up to a third of the interval, so that not all CoreDNS pods reload at the same moment. Before that, the kubelet must update the mounted ConfigMap file in the pod, which can take up to about a minute. In total, about two minutes can pass between your edit and the first new log line.

If the new Corefile has an error, CoreDNS keeps running with the old configuration and writes an error to its log.

Now turn on the query log. Open the ConfigMap in your editor:

```sh
kubectl -n kube-system edit configmap coredns
```

Add the line `log` inside the server block, on its own line, for example right after `errors`. Save the file and close the editor. Wait about two minutes, then read the logs again:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=20
```

Now a line appears for each lookup of the `fetcher` pod. Search for the failed lookups:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=200 | grep NXDOMAIN
```

Each matching line starts with the address of the client and contains the name with a trailing dot and the code `NXDOMAIN`.

You can now turn on the query log of CoreDNS and read its lines. One question is still open: a line for every query is a lot of data on a busy cluster, and most of it is about lookups that worked.

## Common pitfalls

> [!WARNING]
> The `reload` delay is real. If you read the logs a few seconds after the edit and see nothing new, the change has not arrived yet. A syntax error in the Corefile does not stop CoreDNS, but CoreDNS keeps the old file, so always check the CoreDNS logs for a reload error. Logging every query on a busy cluster writes a large amount of data, and the lines contain the names that applications look up, which can be sensitive.
