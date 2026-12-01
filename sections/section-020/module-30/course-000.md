# OpenTelemetry Collector Pipelines

Proxies and applications create spans, but something must receive them, change them and store them. The OpenTelemetry Collector is a program that does this work. It receives telemetry, processes it in steps and exports it to a backend, which is the system that stores the data and answers queries.

When you know how a collector is built, you can read any collector configuration, place a processor in the right order and decide where sampling should happen. Jaeger v2 is built on the OpenTelemetry Collector, so the Jaeger in your playground uses the same configuration language as any other collector.

The rule to remember is this: a collector pipeline is a list of receivers, then processors in order, then exporters, for one kind of signal.

## What you will learn

After this module, you can:

- explain what a collector does and what the OpenTelemetry Protocol (OTLP) is;
- read a collector configuration and name its receivers, processors, exporters, extensions and pipelines;
- explain the purpose and the order of the batch and memory limiter processors;
- tell head sampling and tail sampling apart;
- change a pipeline and restart the collector.

## How the module is laid out

You start with **The Collector And OTLP**, which explains what a collector does and how spans reach it. **The Structure Of A Collector Configuration** then walks through the blocks of a configuration file and the pipelines that join them. **Processors: Batch, Memory Limiter And Attributes** shows the processors that most pipelines use and the order they need. **Sampling In The Collector** closes the module with the choice between deciding at the start of a trace and deciding at its end.

Labs follow the parts they practise, so you can try each skill right away.

## Before you start

You should know what a span and a trace are. A span records one unit of work with a start time and a duration, and all spans of one request share a trace ID. The collector itself is explained from the start.

## Your playground

Your playground is a single-node `kind` cluster that runs Kubernetes v1.37. A client sends requests through two Envoy proxies to a web server, and both proxies send their spans to Jaeger. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `monitoring` | Deployment `jaeger` and Service `jaeger` (ports 4317, 4318 and 16686) | Jaeger v2 stores spans. It receives OTLP on 4317 and 4318 and answers queries on 16686 |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy that starts the trace and forwards to `backend-proxy` |
| `starfleet` | Deployment `backend-proxy` | A second Envoy proxy that forwards to `probe` |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) with the paths `/status/{code}` and `/delay/{seconds}` |
| `starfleet` | Deployment `caller` and Pod `shuttle` | `caller` sends requests through `edge` in a loop. `shuttle` has `curl` |

The Jaeger web interface also opens in a browser tab of the playground, on host port 26686 (`http://127.0.0.1:26686`).

`kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
