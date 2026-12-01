# Sampling In The Collector

Storing every span of every request is often too expensive. Sampling keeps only a part of the traces. A collector can sample in two ways, and the difference decides which traces you can still find when something goes wrong.

On this page, you learn head sampling and tail sampling, what each one costs, and where the sampling decision is made in your playground.

## Head sampling

Head sampling decides at the start of a trace, before the system knows how the request ends. The decision is made once, at the first service, and every later service follows the flag in the trace context.

A probabilistic sampler keeps a fixed share, for example 10 percent. It is cheap and simple. But it also keeps only a random 10 percent of the slow and failed requests, so a rare error is easily lost. The collector has a `probabilistic_sampler` processor for this. Its main field is `sampling_percentage`.

## Tail sampling

Tail sampling decides after the whole trace has arrived. The `tail_sampling` processor holds the spans of each trace for the time set in `decision_wait`. Then it applies policies, such as keep every trace with an error status, keep every trace slower than a number of milliseconds, and keep a share of the rest. This keeps the traces that matter most.

Tail sampling has a cost. The collector must hold all spans in memory until the decision. All spans of one trace must also reach the same collector instance. With several collector instances, the usual design puts a first layer of collectors in front that routes spans by trace ID, so that one instance in the second layer sees the whole trace.

![Diagram: head sampling decides at the first proxy before the outcome is known, while tail sampling decides in the collector after the whole trace has arrived and can keep errors and slow traces](images/head-vs-tail.svg)

The drawing shows where each decision is made and what each one knows at that moment.

## Where the proxies sample

In the playground, the Envoy proxies make a head decision with their `random_sampling` setting. The collector inside Jaeger then receives only the traces that the proxies already chose. No collector setting can bring back a trace that a proxy did not record.

You can see this stream. Ask Jaeger for the traces of the service `edge` from the last ten minutes:

```sh
since="$(python3 -c 'import datetime as d; print((d.datetime.now(d.timezone.utc) - d.timedelta(minutes=10)).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
until="$(python3 -c 'import datetime as d; print(d.datetime.now(d.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/v3/traces \
  --data-urlencode 'query.serviceName=edge' --data-urlencode 'query.searchDepth=1000' \
  --data-urlencode "query.startTimeMin=$since" --data-urlencode "query.startTimeMax=$until" \
  | jq '[.result.resourceSpans[].scopeSpans[].spans[].traceId] | unique | length'
```

The number is the count of traces Jaeger stored in that window. Wait one minute and run the query again to see how the number grows. This is the head-sampled stream that your collector receives.

You can now say where a sampling decision can happen and what each position costs: head sampling is cheap but blind to the result, and tail sampling sees the result but needs memory and routing.

## Common pitfalls

> [!WARNING]
> Tail sampling needs all spans of a trace in one place. If two collector instances each see half of the spans of a trace, each instance decides on half a trace. Also never put `tail_sampling` after head sampling at the proxy and expect to find rare errors: the proxy already dropped them.
