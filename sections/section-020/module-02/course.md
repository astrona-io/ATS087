---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Finding Slow Hops And Sampling Traces

Users report that some requests are slow. Metrics can confirm that the latency is high, but a trace shows which hop is responsible. A tracing system also has a cost, because recording every request uses CPU, network and storage. Sampling reduces that cost by recording only some requests, and a wrong sampling setting can leave you with no trace of the slow request you need. This module shows how to find a slow request in a tracing backend and how to control sampling.

Keep one sentence in mind: **the slow hop is the span whose own time, its duration minus the duration of its children, is large, and a trace exists only if the request was sampled.**

The module has two parts. The first part explains how to read the timing of nested spans and how to search for slow traces. The second part explains sampling, where the decision is made and what happens when it is set to zero.

## Learning objectives

After this module you can:

- Compute the own time of a span from its duration and the durations of its children.
- Search a tracing backend for traces slower than a given duration.
- Read the request path and status from the tags of a span.
- Explain head-based sampling and the meaning of a sampling percentage.
- Change the sampling rate of an Envoy proxy and say why the pods must restart.

## Before you start

You need the trace and span model and the `traceparent` header. The playground commands use `jq`, a tool that filters JSON, on your own machine.

Your playground is a single-node kind cluster running Kubernetes 1.35. A client pod sends requests with different delays through two Envoy proxies to a web server.

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `jaeger` | The tracing backend with the query API on port 16686 |
| `starfleet` | Deployment `edge` | The first Envoy proxy, with the sampling setting |
| `starfleet` | Deployment `backend-proxy` | The second Envoy proxy |
| `starfleet` | Deployment `probe` | A web server with the paths `/delay/{seconds}` and `/status/{code}` |
| `starfleet` | Pod `caller` | Sends requests to `/status/200`, `/delay/1` and `/delay/3` in a loop |
| `starfleet` | Pod `shuttle` | A client pod with `curl` |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
