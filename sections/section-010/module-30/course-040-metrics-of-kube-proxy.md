# Metrics Of kube-proxy

kube-proxy is the Kubernetes component that runs on every node and programs the rules that send traffic for a Service to its endpoints. In the default mode it writes iptables rules, and in other modes it writes IPVS or nftables rules. When Service routing is slow or wrong, kube-proxy metrics show whether the rule programming is the cause. Before you can read them, Prometheus has to reach them, and in many clusters it cannot.

## Where the metrics come from

kube-proxy serves Prometheus metrics on the path `/metrics` of its metrics port, 10249 by default. The address comes from the field `metricsBindAddress` of the kube-proxy configuration. In many clusters, including kind, the default is `127.0.0.1:10249`. At that address only processes on the node can read the metrics, and Prometheus cannot scrape them from a pod. To scrape them, the administrator sets `metricsBindAddress` to `0.0.0.0:10249` and restarts kube-proxy.

Once the endpoint is reachable, a few metrics tell you how well kube-proxy keeps up with changes.

## The main metrics

- `kubeproxy_sync_proxy_rules_duration_seconds`: a histogram of how long one rule synchronization takes. A slow value on a node with many Services shows that rule programming is heavy.
- `kubeproxy_sync_proxy_rules_last_timestamp_seconds`: the time of the last successful synchronization. A value that stops growing shows that kube-proxy is stuck.
- `kubeproxy_network_programming_duration_seconds`: a histogram of the time from a change of a Service or an endpoint to the moment the rules are in place.
- `kubeproxy_sync_proxy_rules_endpoint_changes_total`: a counter of endpoint changes that kube-proxy has processed.

Because these are histograms, you compute a quantile as in `histogram_quantile(0.95, sum by (le) (rate(kubeproxy_sync_proxy_rules_duration_seconds_bucket[5m])))`.

## Checking the metrics address in the playground

Read the configuration of kube-proxy in the cluster:

```sh
kubectl -n kube-system get configmap kube-proxy -o jsonpath='{.data.config\.conf}'
```

Find the line `metricsBindAddress`. If it is empty or `127.0.0.1:10249`, Prometheus cannot reach the endpoint from a pod. List the kube-proxy pods and their node:

```sh
kubectl -n kube-system get pods -l k8s-app=kube-proxy -o wide
```

You now know where the metrics of kube-proxy come from and why a scrape can fail. You also have the full set of saturation signals for a node network.

## Common pitfalls

> [!WARNING]
> A missing kube-proxy target in Prometheus is usually the bind address, not a fault of kube-proxy. Check `metricsBindAddress` before you look anywhere else. If the cluster has no kube-proxy because the network plugin replaces it, these metrics do not exist.
