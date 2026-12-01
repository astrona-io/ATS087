# Auditing DNS Traffic With CoreDNS Logs

Almost every connection in a cluster starts with a DNS lookup. A pod asks for a name such as `probe.starfleet.svc.cluster.local`, and the cluster DNS server answers with an IP address. When a lookup fails, the application often reports only a vague connection error.

CoreDNS is the DNS server of a Kubernetes cluster. Its metrics tell you how many lookups failed. They do not tell you which name failed or which pod asked for it. For that detail, you need a query log: one line for each lookup, with the client address, the name and the answer.

CoreDNS does not write a query log by default. In this module, you turn the log on, read each field of a line, keep only the lines that matter for an audit and find the pod behind a failed lookup.

## What you will learn

After this module, you can:

- read the Corefile of a cluster and find its server block;
- turn on the `log` plugin and explain each field of a query line;
- log only some answers with the `class` option, for example only failed lookups;
- explain how the `reload` plugin applies a changed Corefile, and why that takes time;
- find the pod that sent a failed query from the client address in the log.

## How the module is laid out

You start with **The Corefile And The Log Plugin**, which explains how CoreDNS is configured, how to turn on the query log and what each field of a line means. **Selecting And Reading DNS Logs** then limits the log to failed lookups and uses the lines to answer two audit questions: which name failed, and which pod asked for it.

## Before you start

You should know pods, Deployments, ConfigMaps and `kubectl logs`. A ConfigMap is a Kubernetes object that stores configuration files, which pods can mount as files. You should also know three DNS ideas: a name, a record type such as `A`, and a response code. The response code `NXDOMAIN` means that the name does not exist.

## Your playground

Your playground is a single-node `kind` cluster that runs Kubernetes v1.35. CoreDNS runs in `kube-system` and does not log queries yet. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The cluster DNS server, with the pod label `k8s-app=kube-dns` |
| `kube-system` | ConfigMap `coredns` | Holds the `Corefile`, the configuration of CoreDNS |
| `starfleet` | Deployment `fetcher` | A client that looks up the missing name `nosuch` in a loop |
| `starfleet` | Deployments `edge` and `probe` | An Envoy proxy and a web server that `fetcher` also calls |

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
