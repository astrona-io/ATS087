---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Other Formats And The Proxy Configuration

`traceparent` is the standard, but older systems use other headers. A trace breaks when two services in a chain use different formats and neither reads the other. This part names the common formats and shows where a proxy is told which one to use.

## B3

B3 is the format that Zipkin defined. It has a multi-header form: `X-B3-TraceId`, `X-B3-SpanId`, `X-B3-ParentSpanId` and `X-B3-Sampled`. It also has a single-header form, `b3`, with the value `{TraceId}-{SpanId}-{SamplingState}`. Older instrumented services and some meshes still use it.

## Propagators

In OpenTelemetry, a propagator is the component that reads and writes the context in one format. An SDK can use several at once. The environment variable `OTEL_PROPAGATORS` lists them, for example `tracecontext,baggage` or `tracecontext,baggage,b3`. When a service reads several formats, it can bridge two parts of a system that use different ones.

## Proxy configuration

Envoy has a `tracing` block in its HTTP connection manager. It names a provider, such as the OpenTelemetry provider that sends spans to a collector, and sets the share of requests to sample:

```yaml
tracing:
  random_sampling:
    value: 100
  provider:
    name: envoy.tracers.opentelemetry
```

In Istio, the `Telemetry` resource of the API group `telemetry.istio.io` selects the provider and the sampling percentage with the fields `tracing`, `providers` and `randomSamplingPercentage`.

## Try it

<!-- astrona:playground:renew -->

Read the tracing block of the proxy in the playground:

```sh
kubectl -n starfleet get configmap -o yaml | grep -n -A8 'tracing:'
```

Find `random_sampling` and the `provider`. The value of `random_sampling` is the percentage of requests that the proxy samples when the request has no sampling flag of its own.

You now know the formats and where the proxy decides. The last part puts this to use when a trace is incomplete.

## Common pitfalls

> [!WARNING]
> A service that reads only B3 ignores a `traceparent` header, and one that reads only `traceparent` ignores B3. Both start new traces. Check which propagators each service uses before you look for any other cause.
