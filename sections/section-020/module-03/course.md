---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# OpenTelemetry Collector Pipelines

Proxies and applications create spans, but something must receive them, change them and store them. The OpenTelemetry Collector is a program that does that: it receives telemetry, processes it in steps and exports it to a back end. This module explains the OTLP protocol, the structure of a collector configuration, the processors that change spans, and how sampling works inside a collector.

Keep one sentence in mind: **a collector pipeline is a list of receivers, then processors in order, then exporters, for one kind of signal.**

Jaeger v2 is built on the OpenTelemetry Collector, so the Jaeger in the playground uses the same configuration language. The module has four parts: the collector and OTLP, the configuration structure, the processors, and sampling in the collector.

## Learning objectives

After this module you can:

- Explain what a collector does and what the OpenTelemetry Protocol (OTLP) is.
- Read a collector configuration and name its receivers, processors, exporters, extensions and pipelines.
- Explain the purpose and the order of the batch and memory limiter processors.
- Tell head sampling and tail sampling apart.
- Change a pipeline and restart the collector.

## Before you start

You need the idea of a span and a trace. The module explains the collector from the start.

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
