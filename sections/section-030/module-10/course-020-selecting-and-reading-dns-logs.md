# Selecting And Reading DNS Logs

A query log that holds every lookup is easy to turn on, but it fills storage fast and hides the few lines that matter. For an audit of failed lookups, you only need the failures. The `log` plugin of CoreDNS can write only the answers you choose.

On this page, you find the pod behind a failed lookup, then limit the log to failed lookups and check that the change works.

## Reading a line for an audit

An audit asks who did what, when, and with what result. A CoreDNS query line answers most of these questions:

- **Who:** the `{remote}` field. For a query from a pod, it is the IP address of the pod.
- **What:** the name and the record type.
- **Result:** the response code.
- **When:** the time of the line. `kubectl logs --timestamps` adds a timestamp to each line.

The `fetcher` pod in your playground looks up the name `nosuch`, which does not exist. Read the first failed lookups, with timestamps:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=300 --timestamps | grep NXDOMAIN | head -n 3
```

Note the client address at the start of each line, after the timestamp, and the name that was asked for.

## From an address to a pod

A log line gives an IP address, not a pod name. To find the pod, you compare the address with the IP addresses of the pods in the cluster. `kubectl get pods -A -o wide` lists every pod with its IP address and its node:

```sh
kubectl get pods -A -o wide
```

Find the address from the log in the `IP` column. It belongs to the `fetcher` pod in the `starfleet` namespace. You can also read the address of that pod directly and keep it for later:

```sh
kubectl -n starfleet get pods -l app=fetcher -o jsonpath='{.items[0].status.podIP}'
```

If the label is different in your cluster, list the pods of the namespace first and use the name of the pod:

```sh
kubectl -n starfleet get pods -o wide
```

This lookup works only while the pod exists. When a pod is deleted, its address is free, and a later pod can get the same address. In a real cluster, a log collector adds the pod name to each line when it ships the line to a log store. By the time you look, the pod may already be gone. For a manual audit, always match both the address and the time.

## Selecting by response class

The `log` plugin also has a block form with a `class` option. The option chooses which kinds of answers CoreDNS writes. There are four classes:

- `success`: answers with the code `NOERROR`.
- `denial`: answers with `NXDOMAIN`, and answers with `NOERROR` that hold no record (the name exists, but not with the asked record type).
- `error`: all other response codes, such as `SERVFAIL` or `REFUSED`.
- `all`: every answer. This is the default.

In a Corefile, the block form looks like this:

```text
log . {combined} {
    class denial
}
```

The first argument is a name filter. `.` means every name, and a name such as `example.org` limits the log to that zone. The second argument is the format. `{combined}` is a predefined format name; without it, CoreDNS uses the default format. With `class denial`, only failed lookups stay in the log, which is what this audit needs.

The `log` plugin only decides what CoreDNS writes. It never changes the answer that CoreDNS sends to the client.

Now limit the log in your playground. Open the ConfigMap again:

```sh
kubectl -n kube-system edit configmap coredns
```

Replace the plain `log` line with the block shown above, save the file and wait about two minutes for the reload. Then check that successful lookups no longer appear in the last minute of the log:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --since=60s | grep -c NOERROR
```

After the reload, the count should be zero. If the minute still includes lines from before the reload, run the command again a minute later.

You can now name the failed name, the client and the response code of a query, and you can keep the log small. DNS is only one kind of traffic, though. Most requests in a cluster are HTTP requests, and those need the log of the proxy that carries them.

## Common pitfalls

> [!WARNING]
> `class denial` also writes answers with `NOERROR` and no record, so a name that exists without a record of the asked type shows up as a denial. A client address is not a pod name: always match the address and the time before you blame a pod. When you switch to the block form, remove the old plain `log` line, or each query is logged twice.
