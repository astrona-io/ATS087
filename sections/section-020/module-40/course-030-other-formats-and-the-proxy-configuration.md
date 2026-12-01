# Other Formats And The Proxy Configuration

`traceparent` is the standard, but older systems use other headers. A trace breaks when two services in a chain use different formats and neither one reads the other. Each side then starts a trace of its own, even though both forward context correctly.

On this page, you learn the most common older format, how OpenTelemetry handles several formats at once, and where a proxy is told how to trace. Then you read the tracing block of a proxy in your playground.

## The B3 format

B3 is the format that Zipkin, an older open-source tracing system, defined. It has a multi-header form with four headers: `X-B3-TraceId`, `X-B3-SpanId`, `X-B3-ParentSpanId` and `X-B3-Sampled`. It also has a single-header form, `b3`, with the value `{TraceId}-{SpanId}-{SamplingState}`. Older instrumented services and some service meshes still use it.

## Propagators

In OpenTelemetry, a propagator is the component that reads and writes the context in one format. A software development kit (SDK) can use several propagators at once. The environment variable `OTEL_PROPAGATORS` lists them, for example `tracecontext,baggage` or `tracecontext,baggage,b3`.

A service that reads several formats can bridge two parts of a system that use different ones. So when an older B3 service and a newer `traceparent` service must share traces, the service between them is the place to add both propagators.

## The tracing block of Envoy

Envoy has a `tracing` block in its HTTP connection manager, the Envoy filter that handles HTTP traffic. The block names a provider, such as the OpenTelemetry provider that sends spans to a collector, and sets the share of requests to sample:

```yaml
tracing:
  random_sampling:
    value: 100
  provider:
    name: envoy.tracers.opentelemetry
```

In Istio, the `Telemetry` resource of the API group `telemetry.istio.io` does the same job. Its fields `tracing`, `providers` and `randomSamplingPercentage` select the provider and the sampling percentage.

Now read the tracing block of the proxies in the playground:

```sh
kubectl -n starfleet get configmap -o yaml | grep -n -A8 'tracing:'
```

Find `random_sampling` and the `provider`. The value of `random_sampling` is the percentage of requests that the proxy samples when the request has no sampling flag of its own.

You now know the formats a trace can travel in and where the proxy makes its tracing decision. What remains is a method for the day a trace comes back incomplete.

## Common pitfalls

> [!WARNING]
> A service that reads only B3 ignores a `traceparent` header, and one that reads only `traceparent` ignores B3. Both start new traces. Check which propagators each service uses before you look for any other cause.
