---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Auditing HTTP Traffic With Envoy Access Logs

When a request is denied, an audit asks who sent it, what they asked for and what the answer was. A proxy that carries the traffic is the best place to record this, because it sees every request. This module shows how an Envoy proxy writes an access log, why its default format is not enough for an audit and how to switch to a JSON format that holds the client address.

Keep one sentence in mind: **an access log line is only as useful as its format, so choose the fields for the audit and write them in a format that a tool can parse.**

The module has two parts. The first part explains access loggers, the default text format and the format operators. The second part explains the JSON format, the restart that applies it and how to read denied requests from the log.

## Learning objectives

After this module you can:

- Describe the access logger of an Envoy listener and where its output goes.
- Explain why the default text format cannot identify the client.
- Write a `json_format` that holds the client address, method, path and response code.
- Explain why a changed Envoy configuration needs a restart in this setup.
- Find denied requests and their client in the log.

## Before you start

You need to know pods, Deployments, ConfigMaps and `kubectl logs`. A ConfigMap is an object that stores configuration files for pods. Envoy is a proxy that forwards HTTP traffic according to a configuration file.

Your playground is a single-node kind cluster running Kubernetes 1.35. One Envoy proxy sits in front of a web server, and two clients send requests to it.

| Namespace | Object | What it is |
| --- | --- | --- |
| `starfleet` | Deployment `edge` and ConfigMap `edge-envoy` | The Envoy proxy and its configuration |
| `starfleet` | Deployment `probe` | The web server behind the proxy |
| `starfleet` | Deployment `fetcher` | A client that requests the path `/` |
| `outpost` | Pod `drifter` | A client in another namespace that requests the path `/admin`, which the proxy denies |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
