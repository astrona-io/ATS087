---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Collecting Logs From Nodes And Pods

An audit is only as good as the logs that still exist when someone asks a question. Pods are deleted, containers restart and log files rotate, so a log that is read only with `kubectl logs` is lost sooner than most people expect. This module explains where the container runtime and the kubelet write logs, how rotation removes them, how a node-level collector ships them away, and what the audit log of the Kubernetes API server records.

Keep one sentence in mind: **a container log is a file on the node, and it lives only as long as the container and the rotation rules allow.**

The module has four parts: where logs live, rotation and loss, collectors on the node, and the API server audit log.

## Learning objectives

After this module you can:

- Find the log file of a container on a node and read its format.
- Use the main options of `kubectl logs`.
- Explain how the kubelet rotates logs and when logs are lost.
- Describe how a DaemonSet collector reads and ships node logs.
- Explain the levels and stages of a Kubernetes audit policy.

## Before you start

You need the basics of pods and Deployments. The Envoy proxy `edge` writes an access log line for every request, and it is the example in each part.

Your playground is a single-node kind cluster running Kubernetes 1.35.

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The cluster DNS server |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy. It answers `/admin` with 403 and forwards other paths to `probe`. Its access log uses the default text format |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) |
| `starfleet` | Deployment `fetcher` | Queries the name `nosuch`, which does not exist, and requests `/` from `edge` |
| `outpost` | Pod `drifter` | Requests `/admin` from `edge` in a loop |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
