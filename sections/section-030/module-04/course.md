---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Analysing Logs And Correlating With Traces

Logs answer questions only when you can search them. A denied request needs to be traced to a client, a path and a time, and a slow request needs to be traced to the exact trace in the tracing system. This module explains how to read the fields of an access log, how to count and group lines in the shell, how identifiers join a log line to other records, and what a good audit report holds.

Keep one sentence in mind: **a log line is evidence only when it has a time, a source, an action, a result and an identifier that other records share.**

The module has four parts: the fields of an access log line, counting and grouping, request IDs and trace IDs, and retention and privacy in an audit report.

## Learning objectives

After this module you can:

- Name the fields of the default Envoy access log line.
- Count and group log lines with `grep`, `awk` and `jq`.
- Use `x-request-id` to find one request in several logs.
- Explain how a trace ID in a log joins the log to a trace.
- List what an audit record holds and how to treat personal data and retention.

## Before you start

You need the basics of the shell. The Envoy proxy `edge` and the client `drifter` are the example.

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
