# Debugging A Broken Trace

A broken trace is frustrating because the evidence you need is the part that is missing. But a broken trace has a typical shape, and the shape points to the cause.

On this page, you learn the four common shapes, the checks that tell them apart, and the role of the sampled flag. Then you send a request that is not sampled and see what reaches Jaeger.

## The shapes

Each shape has a small set of likely causes:

- A trace with only one span: the later services did not receive the context, or they did not send spans.
- Two traces for one request: a service in the middle did not forward the headers, so the second part started its own trace.
- No trace at all: the sampled flag was `00`, the sampling percentage is zero, or the spans did not reach the collector.
- A span whose parent is missing: the service that created the parent did not send its spans, or the collector dropped them.

## The checks

The checks follow the path of the request, from the start to the first hop that is missing:

1. Send a request with a known trace ID, so that you search by the ID, not by a guess.
2. Fetch the trace from Jaeger and list the services in it. The first service that is missing is the first place to look.
3. Look at the headers that reach that service. A tool that returns the received headers shows the `traceparent` that arrived.
4. Check the sampled flag, because a `00` flag stops recording in every later hop that respects it.

## The sampled flag

When a service receives `traceparent` with the flag `00`, it treats the trace as not sampled and records no spans, unless it is set to make its own decision. A client that always sends `00` therefore hides every trace behind it.

You can see this in the playground. Send a request with the sampled flag set to `00` and a new trace ID:

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-00' http://edge.starfleet.svc.cluster.local:8080/status/200
```

Wait a few seconds and fetch it:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/4bf92f3577b34da6a3ce929d0e0e4736
```

If the proxy respects the flag, Jaeger has no trace with that ID. Repeat the request with the flag `01` and compare the two answers.

> [!TIP]
> When you debug tracing, always start with a request that carries a trace ID you wrote yourself. It turns a search through thousands of traces into a single lookup, and an empty answer then means something.

You can now read the shape of a broken trace, name its likely cause and confirm it with a request of your own.

## Common pitfalls

> [!WARNING]
> Do not search for a missing trace by time or by service only. Many requests are running, and you can pick the wrong one. Always send your own trace ID. Also wait a few seconds before you fetch it, because spans are exported in batches.
