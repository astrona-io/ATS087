# Finding Slow Hops And Sampling Traces

Users report that some requests are slow. Metrics can confirm that latency is high, but only a trace shows which hop is responsible. To use traces this way, you must read the timing of nested spans correctly, and you must search a backend that holds thousands of traces.

Tracing also has a cost. Recording every request uses CPU, network and storage. Sampling lowers that cost by recording only some requests. But a wrong sampling setting can leave you with no trace of the slow request you need.

The rule to remember is this: the slow hop is the span whose own time is large, that is, its duration minus the durations of its children. And a trace exists only if the request was sampled.

## What you will learn

After this module, you can:

- compute the own time of a span from its duration and the durations of its children;
- search a tracing backend for traces that are slower than a given duration;
- read the request path and the status code from the tags of a span;
- explain head-based sampling and what a sampling percentage means;
- change the sampling rate of an Envoy proxy and explain why the pods must restart.

## How the module is laid out

You start with **Locating Latency In A Trace**, which explains how to read the timing of nested spans and how to search for slow traces. **Sampling Traces** then explains where the sampling decision is made, how Envoy sets it and what happens when the rate is zero.

Two labs follow the parts, so you can practise the skills right away.

## Before you start

You should know what a span and a trace are. A span records one unit of work with a start time and a duration, and all spans of one request share a trace ID. You should also know that the `traceparent` header carries the trace ID from one hop to the next.

Some commands use `jq` on your own machine. `jq` is a command-line tool that filters JSON.

## Your playground

Your playground is a single-node `kind` cluster that runs Kubernetes v1.37. A client pod sends requests with different delays through two Envoy proxies to a web server. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | `jaeger` Deployment | The tracing backend, with the query API and web interface on port 16686 |
| `starfleet` | `edge` Deployment | The first Envoy proxy, which holds the sampling setting |
| `starfleet` | `backend-proxy` Deployment | The second Envoy proxy |
| `starfleet` | `probe` Deployment | A web server with the paths `/delay/{seconds}` and `/status/{code}` |
| `starfleet` | `caller` pod | Sends requests to `/status/200`, `/delay/1` and `/delay/3` in a loop |
| `starfleet` | `shuttle` pod | A client pod with `curl` |

The Jaeger web interface also opens in a browser tab of the playground, on host port 26686 (`http://127.0.0.1:26686`).

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
