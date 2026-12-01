# Context Propagation Through Applications And Proxies

A trace is only whole when every hop passes the trace context to the next one. The trace context is the small set of values, carried in HTTP headers, that tells the next service which trace and which parent span a request belongs to. A proxy can pass it on for the requests that go through it. An application must pass it on for the requests that it starts itself.

When one hop forgets, the trace breaks into pieces, and the slow service you are looking for is in a piece you cannot find. Knowing which headers carry the context, and who must copy them, lets you find the hop where the chain breaks.

The rule to remember is this: a proxy can continue a trace, but only the application can connect the request that it received with the request that it sends.

## What you will learn

After this module, you can:

- read the fields of the `traceparent` header and explain `tracestate` and `baggage`;
- explain why an application must forward the context headers;
- name the B3 headers and say when two formats clash;
- explain the sampled flag and what happens when it is zero;
- find the hop where a trace breaks.

## How the module is laid out

You start with **The Headers That Carry Context**, which takes the `traceparent` header apart field by field. **What The Application Must Forward** then shows the one place where proxies cannot help. **Other Formats And The Proxy Configuration** covers the older B3 format and where a proxy is told how to trace. **Debugging A Broken Trace** closes the module with the shapes of broken traces and the checks that tell them apart.

Labs follow the parts they practise, so you can try each skill right away.

## Before you start

You should know what a span and a trace ID are. A span records one unit of work, and all spans of one request share a trace ID. Some commands print JSON from Jaeger, and it helps to know how to read nested JSON.

## Your playground

Your playground is a single-node `kind` cluster that runs Kubernetes v1.35. It sends requests through two Envoy proxies to a small web server, and both proxies send their spans to Jaeger. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `jaeger` and Service `jaeger` (ports 4317, 4318 and 16686) | Jaeger v2 stores spans. It receives OTLP on 4317 and 4318 and answers queries on 16686 |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy that starts the trace and forwards to `backend-proxy` |
| `starfleet` | Deployment `backend-proxy` | A second Envoy proxy that forwards to `probe` |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) with the paths `/status/{code}` and `/delay/{seconds}` |
| `starfleet` | Deployment `caller` and Pod `shuttle` | `caller` sends requests through `edge` in a loop. `shuttle` has `curl` |

OTLP is the OpenTelemetry Protocol, which the proxies use to send spans. The Jaeger web interface also opens in a browser tab of the playground, on host port 26686 (`http://127.0.0.1:26686`).

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
