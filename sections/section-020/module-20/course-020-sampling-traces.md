# Sampling Traces

A busy cluster can handle thousands of requests per second. Storing a trace for each one costs more than most teams want to pay. Sampling is the decision to record only a part of the requests.

On this page, you learn where that decision is made, how Envoy sets it and what you lose when the rate is too low. Then you read and change the sampling rate of the `edge` proxy in the playground.

## Head-based sampling

In head-based sampling, the first service makes the decision when the trace starts. It passes the decision to the other services in the sampled flag of the `traceparent` header. So a trace is either recorded completely or not at all, and there are no traces with missing spans.

The cost is that the decision comes before the outcome is known. A slow or failed request has the same chance of being dropped as a fast one.

The other approach is tail-based sampling. Here, a collector waits for the whole trace and then decides, for example to keep every trace that has an error. It needs a component that holds the spans until the trace ends. The examples on this page use head-based sampling only.

![Diagram: the edge proxy makes the sampling decision and writes it into the sampled flag of traceparent; backend-proxy follows the flag, so a sampled request is recorded at both hops and an unsampled request is recorded at none](images/head-sampling.svg)

The drawing shows that only the first proxy decides. Every later hop follows the flag it receives.

## Choosing a rate

The right rate depends on the number of requests and on what you need to find. Take a service with ten requests per second and a rate of 10 percent. It gives one trace per second, which is plenty for common paths. The same rate on a path that runs once a day gives a trace on only one day in ten.

So rare and important paths need a higher rate. In Envoy, a route can carry its own tracing settings, so you can raise the rate for one route without raising it for all traffic.

A practical way to pick a rate is this: estimate how many traces you need per hour to see a problem, divide that by the number of requests per hour, and set the percentage from the result.

## Sampling in Envoy

Envoy keeps the sampling setting in the tracing section of the HTTP connection manager, the Envoy filter that handles HTTP traffic. The field `random_sampling` is the percentage of requests that Envoy traces. The value `100` records every request, and `0` records none.

Two other fields, `client_sampling` and `overall_sampling`, have their own meaning for requests that carry a sampling decision from the client. The examples on this page set only `random_sampling`.

A related setting is `generate_request_id`. Envoy stores its trace decision in a request ID header, so the proxy that starts a trace needs this setting turned on.

Envoy reads this configuration only when it starts. Changing the ConfigMap that holds it does not change a running proxy. You must restart the pods, which for a Deployment is `kubectl rollout restart`.

## The cost of tracing and of a low rate

Tracing has three costs. The proxy spends CPU to build spans and memory to batch them. The network carries the spans to the backend. The backend spends storage and memory to keep them, and an in-memory store drops the oldest traces when it reaches its limit. Sampling lowers all three costs at once, because an unsampled request creates no spans at all.

The usual practice is a low rate in production and a high rate while you investigate a fault. In this playground the rate is a static setting, so each change needs a restart. The restart briefly interrupts the proxy pods.

A low rate has a price. With a rate of 1 percent, one request in a hundred has a trace. A fault that happens on 0.1 percent of requests then shows up in one trace per hundred thousand requests, so you may wait a long time for an example. With a rate of 0 percent, there are no new traces at all. A search then returns only old traces or nothing, which looks the same as a broken tracing backend.

When traces seem to be missing, check in this order: is the backend up, does the proxy export to it, and is the sampling rate above zero.

## Reading and changing the rate

Now look at the sampling rate of the `edge` proxy. Its Envoy configuration is in the ConfigMap `edge-envoy`:

```sh
kubectl -n starfleet get configmap edge-envoy -o yaml | grep -n -B2 -A3 random_sampling
```

The percentage is in the field `value` under `random_sampling`. Next, count the traces that `edge` sent in the last five minutes:

```sh
since="$(python3 -c 'import datetime as d; print((d.datetime.now(d.timezone.utc) - d.timedelta(minutes=5)).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
until="$(python3 -c 'import datetime as d; print(d.datetime.now(d.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))')"
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/v3/traces \
  --data-urlencode 'query.serviceName=edge' --data-urlencode 'query.searchDepth=200' \
  --data-urlencode "query.startTimeMin=$since" --data-urlencode "query.startTimeMax=$until" \
  | jq '[.result.resourceSpans[].scopeSpans[].spans[].traceId] | unique | length'
```

Wait one minute and run the same command again. If the number grew, the proxy is sampling. To change the rate, edit the ConfigMap:

```sh
kubectl -n starfleet edit configmap edge-envoy
```

Change the `value` of `random_sampling` and save. Then restart the proxy, so that Envoy reads the new configuration:

```sh
kubectl -n starfleet rollout restart deployment edge
```

Wait for the rollout to finish before you send requests:

```sh
kubectl -n starfleet rollout status deployment edge
```

After a minute, count the traces again and compare the number with the first one. You now control how many requests become traces.

## What sampling means for your numbers

Sampling also changes the numbers you take from traces. A count of traces is a count of sampled requests. To estimate the real number of requests, divide by the sampling fraction. For request rates and error ratios, use metrics, which count every request. Traces explain single requests, while metrics describe all of them.

The sampled flag also reaches services that you do not control. If the application behind the proxy creates its own spans and follows the flag, it records the same traces that the proxy sampled. If it ignores the flag, the backend can get application spans without a matching proxy span. These show up as traces with a missing root span.

Remember that only the first service makes the sampling decision. The second proxy in this playground has its own `random_sampling` setting too. But a request that arrives with a sampled flag is normally continued, so the setting of the first proxy decides the result for the whole path.

With this, you have the whole method for finding a slow hop: sample enough requests, search by duration, read the nesting of the spans and subtract the child.

## Common pitfalls

> [!WARNING]
> Editing the ConfigMap is not enough, because Envoy reads its configuration only at start. A rollout restart is required. Do not set the rate to 100 percent on a production system before you check the load on the proxy and on the backend. A rate of 0 hides every fault from tracing, so never leave it at 0 after a test.
