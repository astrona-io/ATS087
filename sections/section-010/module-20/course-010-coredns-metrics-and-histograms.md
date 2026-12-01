# CoreDNS Metrics And Histograms

DNS is the one network service that every pod uses before it can reach any other pod or Service. When it slows down, every application slows down with it, and the pod network looks healthy the whole time. To measure DNS, you need to know how a pod's query is answered, which metrics CoreDNS publishes about it, and how a histogram turns a stream of durations into a latency figure you can alert on.

## How a pod resolves a name

A pod's `/etc/resolv.conf` file points to the cluster DNS Service, and it lists search domains such as `starfleet.svc.cluster.local`, `svc.cluster.local` and `cluster.local`. When an application asks for the short name `files`, the resolver appends each search domain in order and sends one query per candidate until one succeeds. A name with fewer dots than the `ndots` option, which is 5 by default, goes through the search list first, so one lookup of an external name can create several queries.

CoreDNS is a DNS server that is configured as a chain of plugins. The `kubernetes` plugin answers names of Services and pods from the Kubernetes API, and the `forward` plugin sends all other names to an upstream resolver. The `prometheus` plugin exposes the metrics on port 9153 at the path `/metrics`.

Every query that CoreDNS answers ends with a code that says how it went.

## Response codes

Every DNS answer has a response code, abbreviated rcode. The three you meet most often are:

- NOERROR: the name exists and the answer is in the response. An empty answer with NOERROR means the name exists but has no record of the requested type.
- NXDOMAIN: the name does not exist.
- SERVFAIL: the server failed to answer, for example because an upstream resolver did not respond.

A steady stream of NXDOMAIN answers is normal in Kubernetes, because the search list produces failed candidates before the correct one. A sudden rise, or a rise of SERVFAIL, is a signal. CoreDNS counts these codes, together with the queries and their durations, in a small set of metrics.

## The CoreDNS metrics

The main metrics have the prefix `coredns_`.

- `coredns_dns_requests_total`: a counter of queries, with labels such as `type` (A, AAAA) and `proto` (udp, tcp).
- `coredns_dns_responses_total`: a counter of answers, with the label `rcode`.
- `coredns_dns_request_duration_seconds`: a histogram of the time to answer a query.
- `coredns_forward_requests_total`: a counter of queries sent to the upstream resolver.

The first two are counters that you already know how to turn into rates. The duration metric is a histogram, which needs a different kind of query.

## Histograms

A histogram does not store each duration. It stores counters for fixed upper bounds called buckets. A histogram metric named `x` publishes three kinds of series: `x_bucket{le="0.005"}`, which counts the observations that took at most 0.005 seconds, `x_sum`, the total of all observed values, and `x_count`, the number of observations. The label `le` means "less than or equal". Buckets are cumulative, so the bucket with `le="0.1"` also holds all observations of the smaller buckets, and the bucket `le="+Inf"` equals `x_count`.

The function `histogram_quantile(0.99, ...)` estimates the value below which 99 percent of observations fall. It needs the rate of the bucket counters grouped by `le`:

```promql
histogram_quantile(0.99, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m])))
```

The estimate is exact only at bucket bounds. Inside a bucket Prometheus assumes an even spread, so a wide bucket gives a rough answer. The average is simpler: divide the rate of `_sum` by the rate of `_count`.

![Diagram: cumulative histogram buckets, where each bucket with a larger le value also counts all faster observations, and the +Inf bucket equals the count](images/histogram-buckets.svg)

The drawing shows why the buckets only grow from left to right: each bucket counts every query at or below its bound, so a query of 3 ms is counted in every bucket from `le="0.004"` up to `+Inf`.

## Measuring DNS in the playground

The `fetcher` pod looks up the name `nosuch` every few seconds, so CoreDNS answers with NXDOMAIN at a steady rate.

List the response codes that CoreDNS has produced and their rates:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum by (rcode) (rate(coredns_dns_responses_total[2m]))'
```

You should see NOERROR and NXDOMAIN. The NXDOMAIN value comes from the `nosuch` lookups.

Read the 99th percentile of the answer time:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=histogram_quantile(0.99, sum by (le) (rate(coredns_dns_request_duration_seconds_bucket[5m])))'
```

The value is in seconds. Then check the count of queries by type:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum by (type) (rate(coredns_dns_requests_total[2m]))'
```

You can also look at the raw buckets to see the cumulative shape:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=coredns_dns_request_duration_seconds_bucket'
```

The values grow with `le`, which is what cumulative means. You can now measure DNS health by hand. Doing it by hand does not scale. The open question is how to make Prometheus evaluate a query on a schedule and act on the result.

## Common pitfalls

> [!WARNING]
> Do not compute a quantile from a bucket counter without `rate()` and without keeping `le` in the `by` clause. A quantile of averages is not an average of quantiles: sum the buckets first, then call `histogram_quantile()`. A rate of NXDOMAIN alone is not a fault, so compare it with the total number of responses before you judge it.
