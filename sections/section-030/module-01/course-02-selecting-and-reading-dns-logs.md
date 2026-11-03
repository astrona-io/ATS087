---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Selecting And Reading DNS Logs

Logging every query is simple, but it fills storage and hides the lines that matter. This part shows how to log only some answers, how to read a line for an audit and how to answer the two audit questions: which name failed and who asked for it.

## Selecting by response class

The `log` plugin has a block form that accepts a `class` option. The option picks the response classes that are logged. The classes are:

- `success`: answers with the code NOERROR.
- `denial`: answers with NXDOMAIN or with NOERROR and no data.
- `error`: all other response codes, such as SERVFAIL.
- `all`: every answer. This is the default.

The block form looks like this in a Corefile:

```text
log . {combined} {
    class denial
}
```

The first argument is a name filter: `.` means every name, and a name such as `example.org` restricts logging to that zone. The second argument is the format. The word `{combined}` is a predefined format name, and the default format is used when you give none. With `class denial` only the failed name lookups remain in the log, which is what the audit in this module needs.

The log plugin only decides what is written. It does not change how CoreDNS answers.

## Reading a line for an audit

An audit asks who did what and when. A DNS line answers part of it:

- Who: the `{remote}` field. For pod traffic it is the IP address of the pod. The pod itself is found by listing pods with their IP addresses, for example with `kubectl get pods -A -o wide`.
- What: the name and the type.
- Result: the response code.
- When: the time stamp, which `kubectl logs --timestamps` adds to each line.

A pod that is deleted gives its address back, and a later pod can receive the same address. For a long audit, match the address with the time of the line.

## Combining with Kubernetes data

A log line alone does not name a pod. The step from an IP address to a pod is a lookup in the cluster: `kubectl get pods -A -o wide` lists every pod with its IP address and node. In a real cluster you ship the DNS log lines to a log system and enrich them with the pod name there, because by the time you look, the pod may be gone.

## Try it

Narrow the log to failed lookups and find the pod that sends them. The pod `fetcher` sends the name `nosuch`.

<!-- astrona:playground:renew -->

Check that `log` is enabled. Read the lines with time stamps and the first matching line:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=300 --timestamps | grep NXDOMAIN | head -n 3
```

Note the client address at the start of the line and the name that was asked for. Find which pod has that address:

```sh
kubectl get pods -A -o wide
```

Compare the address with the column for the pod IP. The pod `fetcher` in `starfleet` should match. You can also fetch its address directly. Save the value for later:

```sh
kubectl -n starfleet get pods -l app=fetcher -o jsonpath='{.items[0].status.podIP}'
```

If the label name differs in your cluster, list the pods first and use the name of the pod:

```sh
kubectl -n starfleet get pods -o wide
```

Now restrict logging to failures. Edit the Corefile and replace the plain `log` line with the block:

```sh
kubectl -n kube-system edit configmap coredns
```

Write the block exactly as shown in the section above, save the file and wait about two minutes. Then check that successful lookups no longer appear:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --since=60s | grep -c NOERROR
```

The count of lines with NOERROR after the reload should be zero, apart from lines older than the reload. You can now name the name, the client and the response code of a failing query, and you can keep the log small. DNS is only one kind of traffic, and the audit of HTTP requests needs the log of the proxy that carries them.

## Common pitfalls

> [!WARNING]
> `class denial` also logs answers with NOERROR and no data, so a name that exists without a record of the asked type shows up as a denial. A client address is not a pod name. Always match the address and the time before you blame a pod. If you replace `log` with the block form, remember to remove the old plain `log` line, because two entries log each query twice.
