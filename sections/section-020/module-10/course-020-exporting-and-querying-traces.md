# Exporting And Querying Traces

The proxies create spans, but a span is useful only when someone can read it. The spans must leave the proxy and reach a tracing backend, which stores them and answers questions about them.

On this page, you follow the spans from Envoy to Jaeger. Then you ask Jaeger for one trace and reduce the answer to the fields you need.

## OpenTelemetry and OTLP

OpenTelemetry is a standard for creating and exporting telemetry. Telemetry is the common name for traces, metrics and logs. OpenTelemetry defines the OpenTelemetry Protocol (OTLP), which carries telemetry from one program to another. OTLP runs over gRPC on port 4317 and over HTTP on port 4318.

A producer such as Envoy sends its spans in batches to an OTLP endpoint. Any backend that accepts OTLP can then store them.

In Envoy, the tracing provider for this is named `envoy.tracers.opentelemetry`. Its configuration has two important fields. `grpc_service` points to an Envoy cluster for the OTLP endpoint. `service_name` is the name that Envoy puts on all its spans.

Envoy reads this configuration when it starts. So after a change to the tracing section, you must restart the proxy pods.

![Diagram: the request goes from shuttle through edge and backend-proxy to probe, while both proxies send their spans to Jaeger over OTLP on port 4317](images/request-and-span-paths.svg)

The drawing shows two separate paths. The request goes through the proxies to `probe`. The spans go from each proxy to Jaeger on a connection of their own.

## Why spans use a separate connection

The spans do not travel inside the request. A proxy keeps finished spans in memory and sends them in batches on its own connection, after the request is done.

This keeps tracing off the path of the request. A slow or unavailable backend does not slow down user traffic. The cost is that spans can be lost if the backend stays unavailable for a long time.

## Jaeger

Jaeger is a tracing backend. It receives spans, stores them, and offers a web interface and an HTTP query API on port 16686. This playground runs Jaeger version 2 with an in-memory store, so all traces are lost when the pod restarts. In a real cluster, Jaeger stores traces in a database.

The web interface uses a query API with these paths:

- `/api/v3/services` lists the service names that have sent spans.
- `/api/traces/<trace-id>` returns one trace.
- `/api/v3/traces` searches for traces. It needs a service name and a time window, and accepts more parameters, for example a minimum duration.

This API is internal to the web interface, not a stable public interface. Check its format again when you upgrade Jaeger.

The web interface itself is open in the browser tab of the playground, on host port 26686. It shows a trace as a timeline, with one bar for each span. That is another view of the same data that the API returns.

## Reading a trace

The answer of `/api/traces/<trace-id>` is JSON. Under `data`, there is a list of traces. Each trace has a list of `spans` and a map called `processes`.

Each span has these fields: `spanID`, `traceID`, `operationName`, `startTime`, `duration`, a list of `tags` and a `processID`. Jaeger gives `startTime` and `duration` in microseconds. The `processID` is a key into `processes`, where you find the service name of the span. With `jq`, you can reduce the answer to just these fields.

The duration of a span includes the time its child spans took. To find where time was spent, compare a span with its child. The difference is the time spent in the span's own service, in the connection and in the proxy itself.

Now read your own trace. The commands below need the request with the fixed trace ID `4bf92f3577b34da6a3ce929d0e0e4736` to be in Jaeger. If the Jaeger pod restarted since you sent it, send it again. First, list the services that have sent spans:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/v3/services
```

You should see the names `edge` and `backend`. Next, fetch the trace and reduce it to the service, the span name and the duration of each span:

```sh
kubectl -n starfleet exec shuttle -- curl -s \
  http://jaeger.monitoring.svc.cluster.local:16686/api/traces/4bf92f3577b34da6a3ce929d0e0e4736 \
  | jq -r '.data[0] as $t | $t.spans[] | [$t.processes[.processID].serviceName, .operationName, .duration] | @tsv'
```

Each line shows a service, a span name and a duration in microseconds. The `/delay/1` path makes `probe` wait one second, so the durations are about one million. Count the spans of the trace:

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

The longest span belongs to the outermost service, because its duration contains all the others. To check the same trace in the browser, paste the trace ID into the search box of the Jaeger tab.

You can now follow one request across two proxies by its trace ID. The harder question is still open: which hop is the slow one.

## Common pitfalls

> [!WARNING]
> Envoy sends spans in batches, so a trace can appear in Jaeger a few seconds after the request. If the API returns an empty result, wait and ask again before you suspect a fault. With an in-memory store, a pod restart deletes all traces. Do not take the longest span as the slow service: the outermost span is always the longest, because it contains the others.
