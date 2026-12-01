# Find The Slowest Request In Jaeger — Solution

Keep `astrona submit --watch` running in a second terminal while you work. It grades the lab again after each change and shows which checks pass, without ending the attempt. Run the commands below in your first terminal.

## Step 1: look at the starting state

List the workloads in both namespaces.

```sh
kubectl -n starfleet-087-020-02-01 get deployments,pods
kubectl -n monitoring-087-020-02-01 get deployments,services
```

The pod `caller` sends a request through `edge` every few seconds, so Jaeger already holds traces of all three paths. The path decides how long `probe` waits before it answers: `/delay/3` waits three seconds. The ConfigMap `latency-report` does not exist yet.

## Step 2: find a slow trace (check `slow-trace-is-slow`)

In the Jaeger UI tab, choose the service `edge`, set the minimum duration to `2.9s` and search. Every trace in the result took at least 2.9 seconds; open one and copy its trace ID from the trace page.

The query API answers the same search. A search needs a time range in RFC 3339 format and a search depth, the maximum number of traces to return. Save the start of the last hour and a time in the future:

```sh
since="$(python3 -c 'import datetime; print((datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(hours=1)).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
until="$(python3 -c 'import datetime; print((datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=1)).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
```

Search for traces of `edge` with a span of at least 2900 milliseconds, and save the answer:

```sh
kubectl -n starfleet-087-020-02-01 exec shuttle -- curl -s -G http://jaeger.monitoring-087-020-02-01.svc.cluster.local:16686/api/v3/traces \
  --data-urlencode query.serviceName=edge \
  --data-urlencode query.durationMin=2900ms \
  --data-urlencode query.startTimeMin="$since" \
  --data-urlencode query.startTimeMax="$until" \
  --data-urlencode query.searchDepth=5 > slow-traces.json
```

Print the trace ID of the first span in the answer and save it:

```sh
trace_id="$(python3 -c 'import json; print(json.load(open("slow-traces.json"))["result"]["resourceSpans"][0]["scopeSpans"][0]["spans"][0]["traceId"])')"
echo "$trace_id"
```

Create the report with this trace ID:

```sh
kubectl -n starfleet-087-020-02-01 create configmap latency-report --from-literal=slow-trace-id="$trace_id"
```

## Step 3: record the request path (check `slow-path-recorded`)

Fetch the whole trace by its ID:

```sh
kubectl -n starfleet-087-020-02-01 exec shuttle -- curl -s \
  "http://jaeger.monitoring-087-020-02-01.svc.cluster.local:16686/api/v3/traces/$trace_id" > slow-trace.json
```

Envoy writes the full request URL into a span attribute, so the path appears in the spans. List every place where a delay path appears:

```sh
grep -o '/delay/[0-9]*' slow-trace.json | sort -u
```

In the Jaeger UI, open a span of the trace and read its tags: the URL ends with the same path. Only `/delay/3` makes `probe` wait about three seconds, so a trace over 2.9 seconds belongs to that path. Add it to the report:

```sh
kubectl -n starfleet-087-020-02-01 patch configmap latency-report --type merge -p '{"data":{"slow-path":"/delay/3"}}'
```

## Step 4: record the slowest service (check `slowest-service-recorded`)

Save the service of the span with the longest duration (from `startTimeUnixNano` to `endTimeUnixNano`):

```sh
slowest_service="$(python3 -c 'import json; t = json.load(open("slow-trace.json"))["result"]; print(max((int(p["endTimeUnixNano"]) - int(p["startTimeUnixNano"]), a["value"]["stringValue"]) for r in t["resourceSpans"] for a in r["resource"]["attributes"] if a["key"] == "service.name" for s in r["scopeSpans"] for p in s["spans"])[1])')"
echo "$slowest_service"
```

The `edge` span covers the whole request, including the time `backend-proxy` and `probe` spend, so it is the longest bar in the Jaeger UI as well. Add the service to the report:

```sh
kubectl -n starfleet-087-020-02-01 patch configmap latency-report --type merge \
  -p "{\"data\":{\"slowest-service\":\"$slowest_service\"}}"
```

## Step 5: test it

Read the report back.

```sh
kubectl -n starfleet-087-020-02-01 get configmap latency-report -o jsonpath='{.data}'; echo
```

It has the three keys. The watch in your second terminal shows every check as passed.

## Step 6: submit

When every check passes, stop the watch and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> A search without a minimum duration returns the fast `/status/200` and `/delay/1` traces as well, and their trace IDs fail the check. Jaeger keeps spans in memory, so the trace ID must come from this Jaeger, not from an earlier run of the lab. Record the service of the longest span, not the service that appears first in the answer.
