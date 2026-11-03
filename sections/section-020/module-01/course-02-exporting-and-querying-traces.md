---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Exporting And Querying Traces

Spans are created in the proxies, but they are useful only when someone can read them. This part follows the spans from the proxy to a tracing backend and shows how to ask the backend for one trace.

## OpenTelemetry and OTLP

OpenTelemetry is a standard for creating and exporting telemetry, which is the collective name for traces, metrics and logs. It defines the OpenTelemetry Protocol, abbreviated OTLP, which carries telemetry between programs. OTLP runs over gRPC on port 4317 and over HTTP on port 4318. A producer such as Envoy exports spans in batches to an OTLP endpoint, and any backend that accepts OTLP can store them.

In Envoy the tracing provider is named `envoy.tracers.opentelemetry`. Its configuration names a `grpc_service`, which points to an upstream cluster for the OTLP endpoint, and a `service_name`, which becomes the name that the spans are filed under. Envoy reads this configuration at start. A change to the tracing section needs a restart of the proxy pods.

```mermaid
flowchart LR
  C["client"] --> E["edge Envoy"]
  E --> B["backend Envoy"]
  B --> P["probe"]
  E -->|"OTLP 4317"| J["Jaeger"]
  B -->|"OTLP 4317"| J
```

The diagram shows two paths: the request goes through the proxies, and the spans go to Jaeger on a separate connection.

## Jaeger

Jaeger is a tracing backend. It receives spans, stores them and offers a user interface and an HTTP query API on port 16686. This playground runs Jaeger version 2 with an in-memory store, which means that the traces are lost when the pod restarts. In a real cluster the store is a database.

The query API that the user interface itself uses has these paths:

- `/api/services` lists the service names that have sent spans.
- `/api/traces/<trace-id>` returns one trace.
- `/api/traces?service=<name>` searches for traces of a service. It accepts more parameters, which the next module uses.

This API is the one the web interface uses and is not a stable public interface, so treat the format as something to check when you upgrade. The same web interface is available in a browser on port 16686 and shows the trace as a timeline, with one bar for each span, which is another way to read the same data.

## Why a separate connection

The spans do not travel inside the request. A proxy collects finished spans in memory and sends them in batches on its own connection, after the request is done. This keeps tracing off the path of the request: a slow or unavailable backend does not slow down user traffic, but spans can be lost if the backend stays unavailable for long.

## Reading a trace

The answer of `/api/traces/<trace-id>` is JSON. Under `data` there is a list of traces, and each trace has a list of `spans` and a map `processes`. A span has a `spanID`, a `traceID`, an `operationName`, a `startTime` and a `duration`, both in microseconds, a list of `tags` and a `processID`. The `processID` looks up the service name in `processes`. With `jq` you can reduce the answer to the fields you need.

The duration of a span includes the time its children took. To find where time was spent, compare the duration of a span with the duration of its child. The difference is the time spent in the span's own service, in the connection and in the proxy itself.

## Try it

The commands assume you sent the request with the fixed trace ID in the previous part. Send it once more if the Jaeger pod restarted.

<!-- astrona:playground:renew -->

List the services that have sent spans:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/services
```

You should see the names `edge` and `backend`. Fetch the trace that you created, reduced to the service and the duration of each span:

```sh
kubectl -n starfleet exec shuttle -- curl -s \
  http://jaeger.monitoring.svc.cluster.local:16686/api/traces/4bf92f3577b34da6a3ce929d0e0e4736 \
  | jq -r '.data[0] as $t | $t.spans[] | [$t.processes[.processID].serviceName, .operationName, .duration] | @tsv'
```

Each line shows a service, a span name and a duration in microseconds. The `/delay/1` path makes `probe` wait one second, so the durations are about one million. Count the spans:

```sh
kubectl -n starfleet exec shuttle -- curl -s \
  http://jaeger.monitoring.svc.cluster.local:16686/api/traces/4bf92f3577b34da6a3ce929d0e0e4736 \
  | jq '.data[0].spans | length'
```

Last, find the longest span and the service that owns it:

```sh
kubectl -n starfleet exec shuttle -- curl -s \
  http://jaeger.monitoring.svc.cluster.local:16686/api/traces/4bf92f3577b34da6a3ce929d0e0e4736 \
  | jq -r '.data[0] as $t | $t.spans | max_by(.duration) | $t.processes[.processID].serviceName'
```

The longest span belongs to the outermost service, because its duration contains the others. You can now follow one request across two proxies by its trace ID. The harder question, which hop is slow, is the subject of the next module.

## Common pitfalls

> [!WARNING]
> Spans are exported in batches, so a trace can appear in Jaeger a few seconds after the request. If the API returns an empty result, wait and ask again before you suspect a fault. With an in-memory store a pod restart deletes all traces. Do not take the longest span as the slow service: the outermost span is always longest because it contains the others.
