---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Auditing DNS Traffic With CoreDNS Logs

Metrics tell you how many DNS queries fail. They do not tell you which name failed or which pod asked for it. For an audit that needs this detail, you need a log with one line per query. This module shows how to enable and read the query log of CoreDNS, the DNS server of a Kubernetes cluster, and how to control which queries are written.

Keep one sentence in mind: **the CoreDNS `log` plugin writes one line per query to the standard output, and the line holds the client address, the name, the type and the response code that an audit needs.**

The module has two parts. The first part explains the Corefile, the `log` plugin and the log format. The second part explains how to select what is logged, how to read the lines for an audit and how the `reload` plugin applies a changed Corefile.

## Learning objectives

After this module you can:

- Read the Corefile of a cluster and find the server block.
- Enable the `log` plugin and say what each field of a log line means.
- Restrict logging to some response classes with the `class` option.
- Explain how the `reload` plugin picks up a changed Corefile.
- Identify the pod that sent a failing query from the client address in the log.

## Before you start

You need to know pods, Deployments, ConfigMaps and `kubectl logs`. A ConfigMap is an object that stores configuration files for pods. You need the DNS ideas of a name, a record type and a response code. The response code NXDOMAIN means that the name does not exist.

Your playground is a single-node kind cluster running Kubernetes 1.35. CoreDNS runs in `kube-system` and does not log queries yet.

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The cluster DNS server, with the pod label `k8s-app=kube-dns` |
| `kube-system` | ConfigMap `coredns` | Holds the `Corefile` configuration |
| `starfleet` | Deployment `fetcher` | A client that looks up the missing name `nosuch` in a loop |
| `starfleet` | Deployment `edge` and `probe` | An Envoy proxy and a web server that `fetcher` also calls |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
