---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Sampling In The Collector

Storing every span of every request is often too expensive. Sampling keeps a part of the traces. A collector can sample in two ways, and the difference decides which traces you can still find.

## Head sampling

Head sampling decides at the start of a trace, before the system knows how the request ends. The decision is made once, at the first service, and every later service follows the flag in the trace context. The probabilistic sampler keeps a fixed share, for example 10 percent. It is cheap and simple, but it keeps a random 10 percent of the slow and failed requests as well, and a rare error is easily lost.

The collector has a `probabilistic_sampler` processor for this. Its main field is `sampling_percentage`.

## Tail sampling

Tail sampling decides after the whole trace has arrived. The `tail_sampling` processor holds the spans of each trace for the time `decision_wait`, then applies policies, such as keep every trace with an error status, keep every trace slower than a number of milliseconds, and keep a share of the rest. This keeps the traces that matter most.

Tail sampling has a cost. The collector must hold all spans in memory until the decision, and all spans of one trace must reach the same collector instance. With several collector instances, the usual design puts a first layer in front that routes spans by trace ID, so that one instance sees the whole trace.

## Where the proxies sample

In the playground, the Envoy proxies make a head decision with `random_sampling`. The collector then receives only the traces that were already chosen.

## Try it

<!-- astrona:playground:renew -->

Count how many traces the service `edge` has in Jaeger now:

```sh
kubectl -n starfleet exec shuttle -- curl -s "http://jaeger.monitoring.svc.cluster.local:16686/api/traces?service=edge&limit=100"
```

Count the objects in `data`. Wait one minute and run the query again to see how the number grows. This is the head-sampled stream that your collector receives.

You can now tell where a sampling decision can happen and what each position costs.

## Common pitfalls

> [!WARNING]
> Tail sampling needs all spans of a trace in one place. If two collector instances each see half of the spans of a trace, each instance decides on half a trace. Also never put `tail_sampling` after head sampling at the proxy and expect to find rare errors: the proxy already dropped them.
