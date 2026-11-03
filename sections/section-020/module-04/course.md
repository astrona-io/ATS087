---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Context Propagation Through Applications And Proxies

A trace is only whole when every hop passes the trace context to the next one. A proxy can do this for the requests that pass through it. An application must do it for the requests that it starts itself. This module explains the headers that carry the context, what the application must copy, which formats exist and how to find the hop where a trace breaks.

Keep one sentence in mind: **a proxy can continue a trace, but only the application can connect the request that it received with the request that it sends.**

The module has four parts: the headers, the duty of the application, the other formats and the proxy configuration, and the way to debug a broken trace.

## Learning objectives

After this module you can:

- Read the fields of the `traceparent` header and explain `tracestate` and `baggage`.
- Explain why an application must forward the context headers.
- Name the B3 headers and say when two formats clash.
- Explain the sampled flag and what happens when it is zero.
- Find the hop where a trace breaks.

## Before you start

You need the idea of a span and a trace ID. The playground sends requests through two Envoy proxies to a small HTTP server.

Your playground is a single-node kind cluster running Kubernetes 1.35.

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `jaeger` and Service `jaeger` (ports 4317, 4318 and 16686) | Jaeger v2 stores spans. It receives OTLP on 4317 and 4318 and answers queries on 16686 |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy that starts the trace and forwards to `backend-proxy` |
| `starfleet` | Deployment `backend-proxy` | A second Envoy proxy that forwards to `probe` |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) with the paths `/status/{code}` and `/delay/{seconds}` |
| `starfleet` | Deployment `caller` and Pod `shuttle` | `caller` sends requests through `edge` in a loop. `shuttle` has `curl` |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
