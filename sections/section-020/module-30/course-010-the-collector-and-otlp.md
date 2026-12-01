# The Collector And OTLP

When every application sends its spans straight to the backend, every application must know the address of that backend, its protocol and its retry rules. If the backend changes, every application changes with it. A collector moves that work into one place.

On this page, you learn what the collector does, where it runs and which protocol carries the data. Then you find the receiver of the collector inside the Jaeger in your playground.

## What a collector does

The OpenTelemetry Collector is a standalone program with three jobs. It receives telemetry in one or more formats, it processes it, and it exports it to one or more backends. Telemetry here means traces, metrics or logs.

The collector can run in two common ways. As a Deployment, one set of collector pods serves many workloads. As a DaemonSet, one copy runs on every node, close to the pods that send to it.

Putting a collector between the workloads and the backend has practical effects. The backend can change without a change in the applications. Batching and retries happen in one place. Sampling and filtering rules apply to all services at once.

![Diagram: edge and backend-proxy send spans with OTLP to the collector, which passes them through receivers, processors and exporters before they reach storage](images/collector-pipeline.svg)

The drawing shows the path of a span from a proxy, through the three stages of the collector, to the store.

## OTLP

The OpenTelemetry Protocol (OTLP) is the standard protocol for telemetry. It runs over gRPC, the Remote Procedure Call framework that uses HTTP/2, on port 4317 by default. It also runs over plain HTTP on port 4318, with the paths `/v1/traces`, `/v1/metrics` and `/v1/logs`.

An OTLP message groups spans by resource. The resource describes the service that produced the spans, for example with the attribute `service.name`. This is how the backend knows which service each span belongs to.

## The receiver in the playground

Jaeger v2 has a collector inside, so its configuration shows a real OTLP receiver. Read the configuration from its ConfigMap:

```sh
kubectl -n monitoring get configmap jaeger-config -o jsonpath='{.data.config\.yaml}'
```

Find the `otlp` receiver and its two endpoints: `0.0.0.0:4317` for gRPC and `0.0.0.0:4318` for HTTP. The address `0.0.0.0` means that the receiver accepts connections on every network interface of the pod. Now list the ports of the Service in front of Jaeger:

```sh
kubectl -n monitoring get service jaeger
```

The Service exposes the same ports. That is why the Envoy proxies can send their spans to `jaeger.monitoring.svc.cluster.local:4317`.

You now know what a collector is and how spans reach it. What happens between the receiver and the store is written in the rest of that configuration file.

## Common pitfalls

> [!WARNING]
> A receiver on `127.0.0.1` accepts only connections from inside its own pod. In a collector that other pods must reach, bind to `0.0.0.0`. Also check that the Service port matches the receiver port, or the senders fail with a connection error.
