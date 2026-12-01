# Find A Trace By Its Trace ID — Solution

Keep `astrona submit --watch` running in a second terminal while you work. It grades the lab again after each change and shows which checks pass, without ending the attempt. Run the commands below in your first terminal.

## Step 1: look at the starting state

List the workloads in both namespaces.

```sh
kubectl -n starfleet-087-020-01-01 get deployments,pods
kubectl -n monitoring-087-020-01-01 get deployments,services
```

The proxies `edge` and `backend-proxy`, the web server `probe`, the client `caller` and the pod `shuttle` run in `starfleet-087-020-01-01`. Jaeger runs in `monitoring-087-020-01-01`. The lab opens the Jaeger UI in a browser tab, so you can look at traces there as well as through the query API. Nobody has sent the trace ID `4bf92f3577b34da6a3ce929d0e0e4736` yet, so Jaeger has no trace with that ID.

## Step 2: send the request with your own trace ID (check `trace-exists`)

Send one request from `shuttle` through `edge`, with the `traceparent` header from the task.

```sh
kubectl -n starfleet-087-020-01-01 exec shuttle -- curl -s -o /dev/null \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  http://edge.starfleet-087-020-01-01.svc.cluster.local:8080/delay/1
```

The header has four fields split by dashes: the version `00`, the trace ID, the span ID of the caller, and the flags `01`, which mean "sampled". Because the header is valid, `edge` joins this trace instead of starting a new one, and `backend-proxy` joins it after `edge`. The proxies send their spans to Jaeger a few seconds after the request ends.

## Step 3: record the services (check `services-recorded`)

In the Jaeger UI tab, paste the trace ID into the trace ID box at the top of the page. The trace page shows each span as a bar with the name of its service. The query API gives the same trace as JSON. Save it to a file on your machine:

```sh
kubectl -n starfleet-087-020-01-01 exec shuttle -- curl -s \
  http://jaeger.monitoring-087-020-01-01.svc.cluster.local:16686/api/v3/traces/4bf92f3577b34da6a3ce929d0e0e4736 > trace.json
```

The answer is OTLP JSON: each entry of `resourceSpans` holds the spans of one service, and the attribute `service.name` names it. Save the service names, sorted and joined by commas, in a shell variable and print it:

```sh
services="$(python3 -c 'import json; t = json.load(open("trace.json"))["result"]; print(",".join(sorted({a["value"]["stringValue"] for r in t["resourceSpans"] for a in r["resource"]["attributes"] if a["key"] == "service.name"})))')"
echo "$services"
```

The proxy `backend-proxy` reports its spans as the service `backend`, so the list has `backend` and `edge`. Create the report with this value:

```sh
kubectl -n starfleet-087-020-01-01 create configmap trace-report --from-literal=services="$services"
```

## Step 4: record the span count (check `span-count-recorded`)

Count the spans of every service in the trace. The trace page in the Jaeger UI shows the same total.

```sh
span_count="$(python3 -c 'import json; t = json.load(open("trace.json"))["result"]; print(sum(len(s["spans"]) for r in t["resourceSpans"] for s in r["scopeSpans"]))')"
echo "$span_count"
```

Add the number to the report:

```sh
kubectl -n starfleet-087-020-01-01 patch configmap trace-report --type merge \
  -p "{\"data\":{\"span-count\":\"$span_count\"}}"
```

## Step 5: record the service of the longest span (check `longest-service-recorded`)

A span lasts from `startTimeUnixNano` to `endTimeUnixNano`. Save the service of the span with the longest duration:

```sh
longest_service="$(python3 -c 'import json; t = json.load(open("trace.json"))["result"]; print(max((int(p["endTimeUnixNano"]) - int(p["startTimeUnixNano"]), a["value"]["stringValue"]) for r in t["resourceSpans"] for a in r["resource"]["attributes"] if a["key"] == "service.name" for s in r["scopeSpans"] for p in s["spans"])[1])')"
echo "$longest_service"
```

The span of `edge` starts first and ends last, because `edge` waits for `backend-proxy` and the one-second delay of `probe`. In the Jaeger UI the same span has the longest bar. Add the service to the report:

```sh
kubectl -n starfleet-087-020-01-01 patch configmap trace-report --type merge \
  -p "{\"data\":{\"longest-service\":\"$longest_service\"}}"
```

## Step 6: test it

Read the report back.

```sh
kubectl -n starfleet-087-020-01-01 get configmap trace-report -o jsonpath='{.data}'; echo
```

It has the three keys. The watch in your second terminal shows every check as passed.

## Step 7: submit

When every check passes, stop the watch and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> A `traceparent` header with a wrong length or a typo is not valid, so `edge` ignores it and starts a new trace with a random ID; your trace ID then never appears in Jaeger. The spans reach Jaeger a few seconds after the request, so wait a moment before you read the trace. Sending the same header again adds more spans to the same trace, which changes the span count: record the count after your last request.
