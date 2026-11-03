---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Sampling Traces

A busy cluster can handle thousands of requests per second. Storing a trace for each one costs more than most teams want to pay. Sampling is the decision to record only a fraction of the requests. This part explains where the decision is made, how it is configured in Envoy and what you lose when the fraction is too small.

## Head-based sampling

In head-based sampling the decision is made when the trace starts, at the first service, and it is passed to the other services in the sampled flag of the `traceparent` header. A trace is then either recorded completely or not at all, which avoids traces with missing spans. The cost is that the decision is made before the outcome is known, so a slow or failed request has the same chance of being dropped as a fast one.

The alternative is tail-based sampling, where a collector waits for the whole trace and then decides, for example to keep every trace with an error. It needs a component that holds the spans until the trace ends. This module uses head-based sampling only.

## Choosing a rate

The right rate depends on the request volume and on what you need to find. A service with ten requests per second and a rate of 10 percent gives one trace per second, which is plenty for common paths. The same rate on a path that runs once a day gives a trace only on one day in ten. Rare and important paths therefore need a higher rate, or a rule that always samples them, which a head-based sampler at one proxy cannot do for a single path without extra routing rules.

A practical rule is to estimate how many traces you need per hour to see a problem, divide by the request rate, and set the percentage from that result.

## Sampling in Envoy

Envoy keeps the sampling setting in the route configuration of the HTTP connection manager. The fields are in the tracing section: `random_sampling` is the percentage of requests that are traced, and its value `100` records every request while `0` records none. The field `client_sampling` and the field `overall_sampling` have their own meaning for requests that carry a sampling decision from the client, so the examples in this module set only `random_sampling`.

A related setting is `generate_request_id`. Envoy uses a request ID header to attach a trace decision to the request, so the proxy that starts a trace needs it enabled.

Envoy reads this configuration at start. Changing a ConfigMap that holds it does not change a running proxy. The pods must be restarted, which for a Deployment is `kubectl rollout restart`.

## Sampling and the cost of tracing

Tracing has three costs. The proxy spends CPU to build spans and memory to batch them. The network carries the exported spans to the backend. The backend spends storage and memory to keep them, and an in-memory store has a fixed limit after which it drops the oldest traces. Sampling lowers all three at once, because an unsampled request creates no spans to build, send or store.

The usual practice is a low rate in production and a high rate while you investigate a fault. Because the rate is a static setting in this playground, each change needs a restart, which briefly interrupts the pods of the proxy.

## What a low rate costs

With a rate of 1 percent, one request in a hundred has a trace. A fault that happens on 0.1 percent of requests has one trace in a hundred thousand requests, so you can wait a long time for an example. A rate of 0 percent means that there are no new traces at all. A search then returns only old traces or nothing, and it looks the same as a tracing backend that is broken.

When tracing seems to be missing, check in this order: is the backend up, does the proxy export to it, and is the sampling above zero.

## Try it

The capstone of this section uses the same fault, so read the current value now.

<!-- astrona:playground:renew -->

Show the sampling value of the edge proxy:

```sh
kubectl -n starfleet get configmap edge-envoy -o yaml | grep -n -B2 -A3 random_sampling
```

The percentage is in the field `value` under `random_sampling`. Check how many traces `edge` has now:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://jaeger.monitoring.svc.cluster.local:16686/api/traces \
  --data-urlencode 'service=edge' --data-urlencode 'lookback=5m' --data-urlencode 'limit=200' \
  | jq '.data | length'
```

Wait one minute and run the same command again. If the number grew, the proxy is sampling. To change the value, edit the ConfigMap:

```sh
kubectl -n starfleet edit configmap edge-envoy
```

Change the `value` of `random_sampling` and save. Then restart the proxy so that it reads the file:

```sh
kubectl -n starfleet rollout restart deployment edge
```

Wait for the rollout to finish before you send requests:

```sh
kubectl -n starfleet rollout status deployment edge
```

Run the count of traces again after a minute and compare it with the first value. You now control how many requests become traces. Together with the search by duration, this is the whole method for finding slow hops: sample enough, search by duration, read the nesting and subtract the child.

Sampling also affects the numbers you derive from traces. A count of traces is a count of sampled requests, so to estimate the real request count you divide by the sampling fraction. For rates and error ratios, use metrics, which count every request regardless of sampling. Traces explain individual requests, and metrics describe the whole population.

The sampled flag also reaches services that you do not control. If the application behind the proxy creates its own spans and honours the flag, it records exactly the traces the proxy sampled. If it ignores the flag, you can get spans in the backend without a matching proxy span, which shows as a trace with a missing root.

Finally, remember that sampling is a decision of the first service only. The second proxy in this playground sets its own `random_sampling` too, but a request that arrives with a sampled flag is normally continued, so the setting of the first proxy decides the result for the whole path.

## Common pitfalls

> [!WARNING]
> Editing the ConfigMap is not enough, because Envoy reads the file only at start. A rollout restart is required. Do not set the rate to 100 percent on a production system without checking the load on the proxy and on the backend. A rate of 0 hides every fault from tracing, so never leave it at 0 after a test.
