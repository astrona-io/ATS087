---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Request IDs And Trace IDs

A request often leaves a line in more than one log. To join the lines, they need a shared identifier. This part explains the two identifiers that matter: the request ID and the trace ID.

## x-request-id

Envoy gives each request an `x-request-id` header if it has none, and forwards it to the next hop. A client can also send its own. If the proxy is not at the edge of the network (the setting `use_remote_address` is off, which is the default), Envoy keeps a value that the client sent. The default access log format prints the header, so one search on the ID finds the line in the log of every proxy that handled the request.

## Trace ID

A trace ID names the whole trace in the tracing system. If the log format includes `%REQ(TRACEPARENT)%`, the line holds the full `traceparent` header, and the second dash-separated field is the trace ID. With the ID, a reader of the log fetches the trace from Jaeger with the path `/api/traces/<trace-id>` and sees the other hops and their delay.

## What this gives an audit

An audit record joins three views: the access log says who and what, the trace says how long and through which services, and the request ID ties the lines of several proxies together. Without an identifier, the records are separate stories.

## Try it

<!-- astrona:playground:renew -->

Send a request from `drifter` with an ID of your own:

```sh
kubectl -n outpost exec drifter -- curl -s -o /dev/null -H 'x-request-id: audit-ats087-demo' http://edge.starfleet.svc.cluster.local:8080/admin
```

Find the line in the log of the proxy:

```sh
kubectl -n starfleet logs deployment/edge --tail=200 | grep audit-ats087-demo
```

The line has the path `/admin`, the code 403 and your ID in the quoted field before the authority. The ID is how you find one request in a log of thousands.

You can now find one request. The last part is about what you may keep, and for how long.

## Common pitfalls

> [!WARNING]
> A client can send any `x-request-id` it wants. Use it to search, not as proof of who sent the request. The address of the connection, recorded by the proxy, is the evidence of the source.
