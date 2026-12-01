# Analysing Logs And Correlating With Traces

Logs answer questions only when you can search them. A denied request must be tied to a client, a path and a time. A slow request must be tied to its trace in the tracing system. Each of these steps needs you to know what the fields of a line mean and which identifier links the line to other records.

A log line is evidence only when it has a time, a source, an action, a result and an identifier that other records share. With those, you can count lines, follow one request through several logs and write a short report that someone else can check.

In this module, you read an Envoy access log field by field, count and group its lines in the shell, follow a request by its ID, and write down what you found within the limits of your data.

## What you will learn

After this module, you can:

- name the fields of the default Envoy access log line;
- count and group log lines with `grep`, `awk` and `jq`;
- use `x-request-id` to find one request in several logs;
- explain how a trace ID in a log line joins the line to a trace;
- list what an audit record holds, and how to treat personal data and retention.

## How the module is laid out

You start with **The Fields Of An Access Log Line**, which names every field of the default Envoy line. **Counting And Grouping Log Lines** turns lines into counts with shell tools, for text logs and for JSON logs. **Request IDs And Trace IDs** shows how one identifier finds the same request in several logs and in the tracing system. **Retention, Privacy And The Audit Report** ends with what to keep, for how long, and how to state a result.

## Before you start

You should be at ease in a shell and know pipes, `grep` and `sort`. The Envoy proxy `edge` and the client `drifter` are the example in each part.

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
