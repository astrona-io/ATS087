# Collecting Logs From Nodes And Pods

An audit is only as good as the logs that still exist when someone asks a question. Pods are deleted, containers restart and log files rotate. A log that you only read with `kubectl logs` is lost sooner than most people expect.

A container log is a file on the node, and it lives only as long as the container and the rotation rules allow. To keep it, a program on the node must copy it to a store with its own retention. Changes to the cluster itself leave a different record: the audit log of the Kubernetes API server.

In this module, you follow a log line from the application to a file on the node, see when that file disappears, learn how a collector ships it away, and read how the API server records who changed what.

## What you will learn

After this module, you can:

- find the log file of a container on a node and read its format;
- use the main options of `kubectl logs`;
- explain how the kubelet rotates logs and when logs are lost;
- describe how a DaemonSet collector reads and ships node logs;
- explain the stages and levels of a Kubernetes audit policy.

## How the module is laid out

You start with **Where Container Logs Live**, which follows a log line to its file on the node and to `kubectl logs`. **Log Rotation And Log Loss** shows the limits that remove old lines and the events that delete a log without warning. **Collectors On The Node** explains how a DaemonSet collector reads the files and ships them to a log store. **The Kubernetes API Server Audit Log** ends the module with the record of changes to the cluster itself.

## Before you start

You should know pods, Deployments and `kubectl logs`. A DaemonSet is a workload that runs one pod on every node; the third part explains how a collector uses it. The Envoy proxy `edge` writes one access log line for every request, and it is the example in each part.

## Your playground

Your playground is a single-node `kind` cluster that runs Kubernetes v1.35:

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The DNS server of the cluster |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy. It answers `/admin` with 403 and forwards other paths to `probe`. Its access log uses the default text format |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) |
| `starfleet` | Deployment `fetcher` | Looks up the name `nosuch`, which does not exist, and requests `/` from `edge` |
| `outpost` | Pod `drifter` | Requests `/admin` from `edge` in a loop |

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
