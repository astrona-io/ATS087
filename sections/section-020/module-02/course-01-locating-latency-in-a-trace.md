---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Locating Latency In A Trace

When a request takes three seconds, the question is where the three seconds went. A trace answers it, but only when you read the nesting of the spans correctly. This part shows how to compute the time that each service added and how to find the slow requests among thousands of fast ones.

## Duration and own time

The duration of a span covers everything between its start and its end, including the work of its children. The own time of a span is its duration minus the sum of the durations of its direct children, if the children do not overlap. The own time is the time spent in that service, in the connection to the next service and in the proxy itself.

Take a trace with three levels. The outer span of the first proxy lasts 3.02 seconds, the span of the second proxy lasts 3.01 seconds and the application waits 3.00 seconds. The own time of the first proxy is the difference between its duration and the duration of its child, which is 0.01 seconds. The own time of the second proxy is again small. The time is in the application, which the proxies cannot see in more detail. The rule is that the slow hop is the one where the own time is large, and the longest span is not the answer by itself.

```mermaid
flowchart TD
  A["edge span: 3.02 s"] --> B["backend span: 3.01 s"]
  B --> C["wait for probe: about 3.00 s"]
```

The diagram uses example numbers to show that a long outer span can hide a small own time at every proxy.

If a service adds a large own time and has no children, the time is in that service. If the own time is large and the next hop is another service, the time can be in the network between them, in a queue of the proxy or in a retry.

Spans can also overlap. If a service calls two backends at the same time, the sum of the child durations is larger than the parent duration, and the subtraction gives a negative number. In that case use the longest child, because the parent waited for the slowest of them. Spans that run one after another add up, and the gap between them is the own time of the parent.

## Searching for slow traces

A tracing backend stores many traces, so you search for them. The Jaeger query API accepts these parameters on `/api/traces`:

- `service`, the service name. It is required.
- `minDuration` and `maxDuration`, duration limits written with a unit, such as `2s` or `500ms`.
- `lookback`, how far back to search, such as `1h`.
- `limit`, the number of traces to return.
- `tags`, a JSON object of tag values that a span must have.

A search with `minDuration=2s` returns only traces that contain a span longer than two seconds. The match is on spans of the chosen service, so the service you choose matters.

The time axis matters too. Spans have a start time, so the gap between the end of a child and the end of its parent shows work done after the call returned, such as writing the answer to the client. Reading start times as well as durations tells you whether the time went before, during or after the call.

## Tags and the request path

The tags of a span describe the request. A proxy usually records the HTTP method, the URL or path and the status code. The exact tag names depend on the tracer, so list the tags of a real span with `jq` before you rely on a name. A slow trace is then explained by the path in its tags: if every slow trace has the path `/delay/3`, the cause is that path and not the network.

## Try it

The pod `caller` has been sending the three paths for a while. Wait a few minutes after the start so that traces of all three paths exist.

<!-- astrona:playground:renew -->

Search for traces whose `edge` span lasted longer than two seconds:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/traces \
  --data-urlencode 'service=edge' --data-urlencode 'minDuration=2s' \
  --data-urlencode 'lookback=1h' --data-urlencode 'limit=5' \
  | jq -r '.data[].traceID'
```

You get a list of trace IDs. Take the first one and show each span with its service and duration. Replace `<TRACE_ID>` with one of the IDs:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/<TRACE_ID> \
  | jq -r '.data[0] as $t | $t.spans[] | [$t.processes[.processID].serviceName, .operationName, .duration] | @tsv'
```

Look at the tags of one span to see which names the proxy uses:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/<TRACE_ID> \
  | jq -r '.data[0].spans[0].tags[] | [.key, (.value|tostring)] | @tsv'
```

Find the tag that holds the path, and check that it names the slow path. Then compare with the fast requests. Ask for traces that are shorter than one second:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/traces \
  --data-urlencode 'service=edge' --data-urlencode 'maxDuration=500ms' \
  --data-urlencode 'lookback=1h' --data-urlencode 'limit=3' \
  | jq -r '.data[].traceID'
```

You can now find a slow request and read the path that explains it. The remaining question is why some requests have no trace, which depends on sampling.

A good habit is to write down the three numbers before you decide: the duration of the outer span, the duration of its child and the own time. When the own time of every proxy is only a few milliseconds, the proxies are not the cause, and the investigation moves to the application behind them.

## Common pitfalls

> [!WARNING]
> `minDuration` is evaluated on spans of the service in `service`, not on the whole trace. A search with a short `lookback` can miss a slow request that happened earlier. A tag name that you guessed may not exist, so print the tags first. A long outer span is not proof that its service is slow: always subtract the child.
