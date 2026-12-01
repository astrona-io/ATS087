# Request IDs And Trace IDs

One request often leaves a line in more than one log: the proxy at the edge, a proxy in front of the service, and the service itself. Each log alone tells part of the story. To join the parts, the lines need an identifier they share.

On this page, you learn the two identifiers that matter, the request ID and the trace ID, and you find one request among thousands by its ID.

## x-request-id

Envoy gives each request an `x-request-id` header if it has none, and forwards the header to the next hop. A client can also send its own ID. When Envoy is not configured as the edge of the network (the setting `use_remote_address` is off, which is the default), it keeps an ID that the client sent.

The default access log format prints this header. So one search on the ID finds the line for that request in the log of every proxy that handled it.

## Trace ID

A trace ID names a whole trace in a tracing system such as Jaeger. A trace is the record of one request across all the services it passed through. The `traceparent` header carries the trace ID from service to service. Its value has four fields split by dashes, and the second field is the trace ID.

If the log format includes `%REQ(TRACEPARENT)%`, each line holds the full header. With the trace ID from a line, you fetch the trace from Jaeger at the path `/api/traces/<trace-id>` and see every hop of the request and its delay.

![Diagram: joining log lines and traces with shared identifiers](images/joining-records.svg)

The drawing shows two proxies writing the same `x-request-id` into their logs, and the trace ID leading from a line to its trace in Jaeger.

## What this gives an audit

An audit record joins three views. The access log says who did what. The trace says how long it took and which services it passed. The request ID ties the lines of several proxies together. Without a shared identifier, the records are separate stories.

## Finding one request

Send a request from `drifter` with an ID of your own:

```sh
kubectl -n outpost exec drifter -- curl -s -o /dev/null -H 'x-request-id: audit-ats087-demo' http://edge.starfleet.svc.cluster.local:8080/admin
```

Then search for that ID in the proxy log:

```sh
kubectl -n starfleet logs deployment/edge --tail=200 | grep audit-ats087-demo
```

The line has the path `/admin`, the code 403 and your ID in the quoted field just before the authority. In a log of thousands of lines, the ID finds exactly this request.

You can now follow one request through every log that recorded it. What remains is to decide how long such records may be kept, and how to write down what they show.

## Common pitfalls

> [!WARNING]
> A client can send any `x-request-id` it likes. Use the ID to search, not as proof of who sent the request. The address of the connection, recorded by the proxy, is the evidence of the source.
