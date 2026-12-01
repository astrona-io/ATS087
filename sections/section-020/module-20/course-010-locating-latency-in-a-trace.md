# Locating Latency In A Trace

A request takes three seconds, and you must find out where those three seconds went. A trace can answer this, but only if you read the nesting of its spans correctly. The longest span is not the answer by itself.

On this page, you learn how to compute the time that each service added to a request. Then you search Jaeger for the slow requests among many fast ones, and read the path that explains them.

## Duration and own time

The duration of a span covers everything between its start and its end, including the work of its child spans. The own time of a span is its duration minus the durations of its direct children, when the children do not overlap. The own time is the time spent in that service, in the connection to the next service and in the proxy itself.

Take a trace with three levels. The span of the first proxy lasts 3.02 seconds. The span of the second proxy lasts 3.01 seconds. The application waits 3.00 seconds. So the own time of the first proxy is 3.02 minus 3.01, which is 0.01 seconds. The own time of the second proxy is also small. The time is spent in the application, which the proxies cannot see in more detail.

![Diagram: the edge span of 3.02 seconds contains the backend span of 3.01 seconds, which contains about 3.00 seconds of waiting for probe, so each proxy adds only about 0.01 seconds of own time](images/own-time.svg)

The drawing uses example numbers. It shows that a long outer span can hide a small own time at every proxy.

So the slow hop is the one with a large own time. What that time means depends on where the span sits:

- If a span has a large own time and no children, the time is in that service.
- If a span has a large own time and its next hop is another service, the time can be in the network between them, in a queue of the proxy or in a retry.

Spans can also overlap. If a service calls two backends at the same time, the sum of the child durations is larger than the parent duration, and the subtraction gives a negative number. In that case, use the longest child, because the parent waited for the slowest one. Spans that run one after another add up, and the gaps between them are the own time of the parent.

Start times matter too. The gap between the end of a child and the end of its parent shows work done after the call returned, such as writing the response to the client. When you read start times as well as durations, you know whether the time went before, during or after the call.

## Searching for slow traces

A tracing backend holds many traces, so you search for the ones you need. Jaeger 2 answers searches on `/api/v3/traces`, and each parameter starts with `query.`:

- `query.serviceName`: the service name. It is required.
- `query.startTimeMin` and `query.startTimeMax`: the time window, written as RFC 3339 times such as `2026-12-01T10:00:00Z`. Both are required.
- `query.durationMin` and `query.durationMax`: duration limits written with a unit, such as `2s` or `500ms`.
- `query.searchDepth`: the number of traces to return.
- `query.attributes`: a JSON object of attribute values that a span must have.

A search with `query.durationMin=2s` returns only traces that contain a span longer than two seconds. Jaeger matches on the spans of the chosen service, so the service you name matters. The answer is in the OpenTelemetry format: the spans sit under `result.resourceSpans[].scopeSpans[].spans[]`, and each span carries its `traceId`.

The tags of a span describe the request. A proxy usually records the HTTP method, the URL or path, and the status code. The exact tag names depend on the tracer. So list the tags of a real span with `jq` before you rely on a name.

A slow trace is often explained by the path in its tags. If every slow trace has the path `/delay/3`, the cause is that path, not the network.

Now try this in the playground. The `caller` pod has been sending requests to the three paths for a while. Wait a few minutes after the start, so that traces exist for all three paths. First set a time window from one hour ago until now:

```sh
since="$(python3 -c 'import datetime as d; print((d.datetime.now(d.timezone.utc) - d.timedelta(hours=1)).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
until="$(python3 -c 'import datetime as d; print(d.datetime.now(d.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
```

Then search for traces whose `edge` span lasted longer than two seconds:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/v3/traces \
  --data-urlencode 'query.serviceName=edge' --data-urlencode 'query.durationMin=2s' \
  --data-urlencode "query.startTimeMin=$since" --data-urlencode "query.startTimeMax=$until" \
  --data-urlencode 'query.searchDepth=5' \
  | jq -r '[.result.resourceSpans[].scopeSpans[].spans[].traceId] | unique[]'
```

You get a list of trace IDs. Take the first one and show each span with its service, name and duration. Replace `<TRACE_ID>` with one of the IDs:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/<TRACE_ID> \
  | jq -r '.data[0] as $t | $t.spans[] | [$t.processes[.processID].serviceName, .operationName, .duration] | @tsv'
```

Subtract the duration of the `backend` span from the duration of the `edge` span. That difference is the own time of the `edge` proxy. Next, print the tags of one span, to see which tag names the proxy uses:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/<TRACE_ID> \
  | jq -r '.data[0].spans[0].tags[] | [.key, (.value|tostring)] | @tsv'
```

Find the tag that holds the path, and check that it names the slow path. Then compare with the fast requests. Ask for traces that are shorter than 500 milliseconds:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/v3/traces \
  --data-urlencode 'query.serviceName=edge' --data-urlencode 'query.durationMax=500ms' \
  --data-urlencode "query.startTimeMin=$since" --data-urlencode "query.startTimeMax=$until" \
  --data-urlencode 'query.searchDepth=3' \
  | jq -r '[.result.resourceSpans[].scopeSpans[].spans[].traceId] | unique[]'
```

The Jaeger tab in the browser offers the same search. Choose the service `edge`, type `2s` into the minimum duration field and select **Find Traces**. Each result opens as a timeline, where the nesting of the spans is easy to see.

> [!TIP]
> Before you decide which hop is slow, write down three numbers: the duration of the outer span, the duration of its child and the own time. When the own time of every proxy is only a few milliseconds, the proxies are not the cause, and you look at the application behind them.

You can now find a slow request and read the path that explains it. One question is still open: why some requests have no trace at all.

## Common pitfalls

> [!WARNING]
> Jaeger checks `query.durationMin` against the spans of the service in `query.serviceName`, not against the whole trace. A search with a narrow time window can miss a slow request that happened earlier. A tag name that you guessed may not exist, so print the tags first. A long outer span does not prove that its service is slow: always subtract the child.
