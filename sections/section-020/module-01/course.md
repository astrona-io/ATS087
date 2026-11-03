---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Spans And Trace Context

A metric tells you that requests are slow. It does not tell you where the time went. A request in a cluster often passes through several proxies and services, and each one adds some delay. Distributed tracing records the path of one request through all of them, with the time spent at every step. This module explains the data model of tracing, how trace context travels in an HTTP header and how a tracing backend stores and returns traces.

Keep one sentence in mind: **every hop of a request creates a span, and all spans of one request share the same trace ID because each hop passes it on in the `traceparent` header.** You will send a request with a trace ID that you choose and then read the trace from Jaeger.

The module has two parts. The first part explains spans, traces and the `traceparent` header. The second part explains how spans are exported with OpenTelemetry and how to read a trace from the Jaeger query API.

## Learning objectives

After this module you can:

- Define a span and a trace and name the fields of a span.
- Read a `traceparent` header and name its four fields.
- Explain how a proxy joins an existing trace instead of starting a new one.
- Describe the path from an Envoy proxy through OTLP to a Jaeger backend.
- Query Jaeger for the services and the spans of one trace ID.

## Before you start

You need to know pods, Services, namespaces and HTTP request headers. A Service is a stable virtual address that forwards to a set of pods. Envoy is a proxy that forwards HTTP traffic. The playground commands use `jq`, a tool that filters JSON, on your own machine, so install it before you start.

Your playground is a single-node kind cluster running Kubernetes 1.35. A request travels from a client through two Envoy proxies to a small web server.

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `jaeger` and Service `jaeger` | The tracing backend: OTLP on port 4317, query API on port 16686 |
| `starfleet` | Deployment `edge` | The first Envoy proxy, which creates spans |
| `starfleet` | Deployment `backend-proxy` | The second Envoy proxy, in front of the web server |
| `starfleet` | Deployment `probe` | A podinfo web server with the paths `/delay/{seconds}` and `/status/{code}` |
| `starfleet` | Pod `shuttle` | A client pod with `curl` |

`kubectl` already points at the playground cluster. Launch the playground now and keep it running while you read the parts:

<!-- astrona:playground -->
