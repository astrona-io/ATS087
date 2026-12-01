# The Four Golden Signals

A service has many metrics, and a dashboard with all of them hides the problem. The four golden signals are a short list of what to watch for any service that answers requests: latency, traffic, errors and saturation. Each signal maps to a metric you already know from CoreDNS, the cluster DNS server that every pod uses, which makes it a good example service.

## The four signals

- Latency is the time to answer a request. CoreDNS publishes it as the histogram `coredns_dns_request_duration_seconds`.
- Traffic is the demand on the service. The counter `coredns_dns_requests_total` counts requests.
- Errors are the requests that fail. The counter `coredns_dns_responses_total` has the label `rcode`. The values `SERVFAIL` and `REFUSED` are failures of the server. `NXDOMAIN` means that the name does not exist, which is a correct answer to a wrong question.
- Saturation is how full the service is. For CoreDNS, the CPU use and the number of requests per pod are the signs.

Three of the four signals are plain measurements. The errors signal needs a decision first.

## Choosing what is an error

The choice of what counts as an error is a decision, not a fact. A client that asks for a name that does not exist gets `NXDOMAIN`, and CoreDNS did its job. A high share of `NXDOMAIN` still helps, because it often shows a misconfigured client. Treat `SERVFAIL` as an error of the service and `NXDOMAIN` as a signal about the clients.

## Reading the signals in the playground

Read the traffic of CoreDNS:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum(rate(coredns_dns_requests_total[2m]))'
```

Then read the response codes:

```sh
kubectl -n starfleet exec shuttle -- curl -s -G http://prometheus.monitoring.svc.cluster.local:9090/api/v1/query \
  --data-urlencode 'query=sum by (rcode) (rate(coredns_dns_responses_total[2m]))'
```

The result has one value for each `rcode`. In the playground, `fetcher` asks for a name that does not exist, so `NXDOMAIN` is present.

You can now name a metric for each signal. A metric still needs someone to watch it, so the open question is how to turn a signal into an alert that people can act on.

## Common pitfalls

> [!WARNING]
> Do not count `NXDOMAIN` as a server error without thought. A service that looks up optional names will always return some. Pick the error codes that mean a fault of the server, and watch the rest as a separate ratio.
