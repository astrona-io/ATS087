# Spans And Trace Context

A metric can tell you that requests are slow. It cannot tell you where the time went. In a cluster, one request often passes through several proxies and services, and each of them adds some delay.

Distributed tracing records the path of one request through all of these hops, with the time spent at each one. In this module, you learn the data model of tracing, how the trace context travels from hop to hop in an HTTP header, and how a tracing backend stores traces and returns them.

The rule to remember is this: every hop of a request creates a span, and all spans of one request share the same trace ID, because each hop passes the ID on in the `traceparent` header.

## What you will learn

After this module, you can:

- define a span and a trace, and name the fields of a span;
- read a `traceparent` header and name its four fields;
- explain how a proxy joins an existing trace instead of starting a new one;
- describe the path that spans take from an Envoy proxy, over OTLP, to a Jaeger backend;
- ask Jaeger for the services it knows and for the spans of one trace ID.

## How the module is laid out

You start with **Spans And The Traceparent Header**, which explains what a span is, how spans form a trace and how the `traceparent` header carries the context between hops. **Exporting And Querying Traces** then follows the spans from the proxy to Jaeger and shows how to read one trace back.

A lab follows the parts, so you can practise the skill right away.

## Before you start

You should know pods, Services, namespaces and HTTP request headers. A Service is a stable virtual address that forwards traffic to a set of pods. Envoy is a proxy: a program that receives HTTP requests and forwards them to another address.

Some commands use `jq` on your own machine. `jq` is a command-line tool that filters JSON, so install it before you start.

## Your playground

Your playground is a single-node `kind` cluster that runs Kubernetes v1.35. A request travels from a client pod, through two Envoy proxies, to a small web server. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | `jaeger` Deployment and Service | The tracing backend: OTLP on port 4317, query API and web interface on port 16686 |
| `starfleet` | `edge` Deployment | The first Envoy proxy, which creates spans |
| `starfleet` | `backend-proxy` Deployment | The second Envoy proxy, in front of the web server |
| `starfleet` | `probe` Deployment | A podinfo web server with the paths `/delay/{seconds}` and `/status/{code}` |
| `starfleet` | `shuttle` pod | A client pod with `curl` |

The Jaeger web interface also opens in a browser tab of the playground, on host port 26686 (`http://127.0.0.1:26686`).

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
