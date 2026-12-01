# Hubble UI And Flow Metrics

`hubble observe` answers a precise question about recent flows. Two other questions come up in an audit. The first is "what talks to what in this namespace?", which is easier to answer with a picture than with a list. The second is "how often does this happen, and since when?", which needs counters that last longer than Hubble's small buffer.

On this page, you use the Hubble UI for the first question and Hubble metrics with Prometheus for the second.

## The Hubble UI

The Hubble UI is a web interface for flows. It reads them from Hubble Relay, so it shows the flows of every node in one place. Its Service `hubble-ui` in `kube-system` listens on port 80. In your playground, the **Hubble UI** browser tab opens it through a port forward. In another cluster, forward the Service yourself and open the local port in a browser:

```sh
kubectl -n kube-system port-forward service/hubble-ui 12000:80
```

The UI first asks you to pick a namespace. It then shows two views of that namespace:

- **The service map.** Each box is a workload or an outside endpoint, and each line is traffic between two of them. It shows at a glance which clients talk to which servers.
- **The flow list.** Below the map, each row is a flow with its source, destination, destination port, verdict and time. You can filter the list, for example to show only dropped flows, and select a row to see more fields of that flow.

Open the Hubble UI tab and pick `starfleet`. You should see `fetcher` and `drifter` both connect to `probe`, and the flows from `drifter` with the verdict dropped. The UI shows the same flows as `hubble observe` through Relay; it adds no data. Use it to find the interesting flows quickly, then use `hubble observe` with filters and `-o json` to record them exactly.

The UI shows only what Hubble Relay can see. If Relay is not running, the UI cannot show flows, and if Relay cannot reach one node's Hubble server, that node's flows are missing.

## Hubble metrics

Hubble metrics turn flows into Prometheus counters. Each Cilium agent counts the flows of its own node and serves the counters on port 9965, at the path `/metrics`. Counters keep growing as long as the agent runs, so Prometheus can store them and show the rate of drops over hours and days, long after the flows themselves have left the buffer.

Hubble metrics are off by default. You choose them with the Helm value `hubble.metrics.enabled`, a list of metric names. Your playground was installed with this setting:

```sh
--set hubble.metrics.enabled="{drop,tcp,flow,icmp}"
```

Each name in the list turns on a group of metrics. These are the ones you use most:

| Name in the list | Metric | Labels |
| --- | --- | --- |
| `flow` | `hubble_flows_processed_total` | `protocol`, `type`, `subtype`, `verdict` |
| `drop` | `hubble_drop_total` | `reason`, `protocol` |
| `tcp` | `hubble_tcp_flags_total` | `flag`, `family` |
| `icmp` | `hubble_icmp_total` | `family`, `type` |
| `dns` | `hubble_dns_queries_total`, `hubble_dns_responses_total` | for example `rcode` |
| `httpV2` | `hubble_http_requests_total`, `hubble_http_request_duration_seconds` | for example `method`, `status` |

The `reason` label of `hubble_drop_total` uses the same names as the `drop_reason_desc` field of a flow, for example `POLICY_DENIED`. The `dns` and `httpV2` metrics count only traffic that Cilium's L7 proxy handles, so they stay empty without L7 policy rules.

A name can carry options after a colon, separated by semicolons. The options `sourceContext` and `destinationContext` add `source` and `destination` labels, for example with the value `namespace` or `pod`:

```sh
--set hubble.metrics.enabled="{drop:sourceContext=namespace;destinationContext=namespace,flow}"
```

Every extra label value is a new time series in Prometheus. `pod` gives one series per pod, which grows quickly in a big cluster; `namespace` is usually enough to point an audit in the right direction.

### Turning metrics on in a running cluster

When Cilium is already installed with Helm, change only this value with `--reuse-values`. Without it, `helm upgrade` starts again from the chart defaults and loses every other setting of the first install:

```sh
helm upgrade cilium cilium --repo https://helm.cilium.io --version 1.21.0-pre.4 \
  --namespace kube-system \
  --reuse-values \
  --set hubble.metrics.enabled="{drop,tcp,flow,icmp}" \
  --wait --timeout 10m
```

The upgrade writes the list into the key `hubble-metrics` of the ConfigMap `cilium-config` and creates the Service `hubble-metrics`. The running agents do not notice the change: they read this setting when they start. Restart them:

```sh
kubectl -n kube-system rollout restart daemonset/cilium
kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
```

The chart can do the restart for you: with the Helm value `rollOutCiliumPods=true`, Helm rolls the agent pods when their ConfigMap changes. Its default is `false`. Cilium also has a dynamic mode for Hubble metrics, which reads the list from a ConfigMap without a restart; it is off by default and this module does not use it.

### Reading the metrics

The agent pods use the node's network, so port 9965 is open on each node's address. You can read one agent's metrics through the API server without any extra tool:

```sh
pod=$(kubectl -n kube-system get pods -l k8s-app=cilium -o jsonpath='{.items[0].metadata.name}')
kubectl get --raw "/api/v1/namespaces/kube-system/pods/$pod:9965/proxy/metrics" | grep '^hubble_drop_total'
```

Each agent counts only its own node. To see the drops of the whole cluster, add up the counters of every agent, which is what Prometheus does for you.

### Scraping with Prometheus

The Service `hubble-metrics` is headless: it has no cluster IP, and its endpoints are the addresses of the agent pods. It carries the annotations `prometheus.io/scrape: "true"` and `prometheus.io/port: "9965"`, which many Prometheus setups use to find targets. The Prometheus server of your playground uses Kubernetes service discovery instead and keeps only the endpoints of `hubble-metrics`:

```yaml
- job_name: hubble
  kubernetes_sd_configs:
  - role: endpointslice
    namespaces:
      names: ["kube-system"]
  relabel_configs:
  - source_labels: [__meta_kubernetes_service_name]
    regex: hubble-metrics
    action: keep
```

Open the Prometheus tab. On the **Status** menu, the target page lists one `hubble` target for each node. Then run these queries:

```promql
sum by (reason) (rate(hubble_drop_total[2m]))
```

```promql
sum by (verdict) (rate(hubble_flows_processed_total[2m]))
```

The first shows drops per second by reason, and `POLICY_DENIED` should be there, because `drifter` keeps calling `probe`. The second shows how the flows split between `FORWARDED` and `DROPPED`. A rising drop rate in a graph tells you when to look; `hubble observe` and the Hubble UI then tell you who.

## Common pitfalls

> [!WARNING]
> After `helm upgrade` the ConfigMap is right, but the agents keep their old setting until you restart them, so port 9965 still serves nothing. Never run `helm upgrade` on Cilium without `--reuse-values` or a full values file, or you lose the settings of the first install, such as Hubble Relay and Hubble UI. The `dns` and `httpV2` metrics stay empty without L7 policy rules. `sourceContext=pod` creates one time series per pod and can overload Prometheus in a large cluster.
