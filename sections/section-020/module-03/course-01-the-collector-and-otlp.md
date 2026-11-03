---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# The Collector And OTLP

When every application sends spans straight to Jaeger, every application must know the address, the protocol and the retry rules of the back end. A collector moves that work into one place. This part explains what the collector does and the protocol that carries the data.

## What a collector does

The OpenTelemetry Collector is a standalone program with three jobs: it receives telemetry in one or more formats, it processes it, and it exports it to one or more back ends. Telemetry here means traces, metrics or logs. The collector can run as a Deployment that many workloads share, or as a DaemonSet with one copy on every node.

Putting a collector between the workloads and the back end has practical effects. The back end can change without a change in the applications. Batching and retries happen in one place. Sampling and filtering rules apply to all services at once.

## OTLP

The OpenTelemetry Protocol (OTLP) is the standard protocol for telemetry. It runs over gRPC, which is the Remote Procedure Call framework on HTTP/2, on port 4317 by default. It also runs over HTTP on port 4318, with the paths `/v1/traces`, `/v1/metrics` and `/v1/logs`. An OTLP message groups spans by resource, which describes the service that produced them, for example the `service.name`.

## Try it

<!-- astrona:playground:renew -->

Jaeger v2 has a collector inside. Read its configuration:

```sh
kubectl -n monitoring get configmap jaeger-config -o jsonpath='{.data.config\.yaml}'
```

Find the `otlp` receiver and its two endpoints, `0.0.0.0:4317` for gRPC and `0.0.0.0:4318` for HTTP. Then list the Service ports:

```sh
kubectl -n monitoring get service jaeger
```

The Service exposes the same ports, which is why the Envoy proxies can send spans to `jaeger.monitoring.svc.cluster.local:4317`.

You now know what a collector is and how spans reach it. The next part reads the structure of its configuration.

## Common pitfalls

> [!WARNING]
> A receiver on `127.0.0.1` accepts only connections from inside its own pod. In a collector that other pods must reach, bind to `0.0.0.0`. Also check that the Service port matches the receiver port, or the senders fail with a connection error.
