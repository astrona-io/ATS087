# Follow A Trace Context Through Two Proxies — Solution

Keep `astrona submit --watch` running in a second terminal while you work. It grades the lab again after each change and shows which checks pass, without ending the attempt. Run the commands below in your first terminal.

## Step 1: look at the starting state

List the workloads in both namespaces.

```sh
kubectl -n starfleet-087-020-04-01 get deployments,pods
kubectl -n monitoring-087-020-04-01 get deployments,services
```

The proxies `edge` and `backend-proxy` report spans to Jaeger as the services `edge` and `backend`. Nobody has sent the trace ID `5b8aa5a2d2c872e8321cf37308d69df2` yet, and the ConfigMap `propagation-report` does not exist.

## Step 2: send the trace context (check `trace-exists-with-two-services`)

The W3C Trace Context header `traceparent` carries a trace from one service to the next. It has four fields split by dashes: the version `00`, the trace ID (32 hexadecimal characters), the span ID of the caller (16 hexadecimal characters) and the trace flags. Send the request with the header from the task:

```sh
kubectl -n starfleet-087-020-04-01 exec shuttle -- curl -s -o /dev/null \
  -H 'traceparent: 00-5b8aa5a2d2c872e8321cf37308d69df2-051581bf3cb55c13-01' \
  http://edge.starfleet-087-020-04-01.svc.cluster.local:8080/status/200
```

`edge` reads the header, creates its own span inside this trace and sends a new `traceparent` to `backend-proxy` with the same trace ID and the span ID of the `edge` span. `backend-proxy` does the same. In the Jaeger UI tab, paste the trace ID into the trace ID box at the top of the page after a few seconds: the trace shows a span of `edge` and, below it, a span of `backend`.

## Step 3: record the trace ID (check `trace-id-recorded`)

The trace ID is the second field of the header. Create the report with it:

```sh
kubectl -n starfleet-087-020-04-01 create configmap propagation-report --from-literal=trace-id=5b8aa5a2d2c872e8321cf37308d69df2
```

## Step 4: record the parent span ID (check `client-parent-recorded`)

Fetch the trace from the query API and save it:

```sh
kubectl -n starfleet-087-020-04-01 exec shuttle -- curl -s \
  http://jaeger.monitoring-087-020-04-01.svc.cluster.local:16686/api/v3/traces/5b8aa5a2d2c872e8321cf37308d69df2 > trace.json
```

Print the service, the span ID and the parent span ID of every span:

```sh
python3 -c 'import json; t = json.load(open("trace.json"))["result"]; [print(a["value"]["stringValue"], p["spanId"], p.get("parentSpanId", "-")) for r in t["resourceSpans"] for a in r["resource"]["attributes"] if a["key"] == "service.name" for s in r["scopeSpans"] for p in s["spans"]]'
```

The parent of the `edge` span is `051581bf3cb55c13`, the span ID from the header. No span in Jaeger has that ID, because the client `curl` reports no spans. The parent of the `backend` span is the span ID of the `edge` span. Add the client span ID to the report:

```sh
kubectl -n starfleet-087-020-04-01 patch configmap propagation-report --type merge -p '{"data":{"client-parent-span-id":"051581bf3cb55c13"}}'
```

## Step 5: record the trace flags (check `trace-flags-recorded`)

The last field of the header is the trace flags. The value `01` sets the "sampled" bit: the caller recorded this trace, so the proxies record their spans too. Add it to the report:

```sh
kubectl -n starfleet-087-020-04-01 patch configmap propagation-report --type merge -p '{"data":{"trace-flags":"01"}}'
```

## Step 6: test it

Read the report back.

```sh
kubectl -n starfleet-087-020-04-01 get configmap propagation-report -o jsonpath='{.data}'; echo
```

The answer shows the keys `client-parent-span-id`, `trace-flags` and `trace-id` with the values from the header. The watch in your second terminal shows every check as passed.

## Step 7: submit

When every check passes, stop the watch and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> A header with a wrong field length is not valid, so `edge` starts a new trace with a random ID and the trace from the task never appears. The parent span ID is the one the client sent, not the span ID of the `edge` span or the `backend` span. The flags field is the text `01`, with the leading zero.
