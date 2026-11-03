---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Traffic Audit Capstone

Solve this question on: `terminal`

An audit needs two kinds of evidence from the cluster. First, which pod keeps asking the cluster DNS server for names that do not exist. Second, which client is denied by the Envoy proxy `edge` in `starfleet`. The DNS server logs nothing yet. The proxy logs in a text format without the client address. The audit tool reads only denied DNS answers, so the DNS log must not hold successful queries.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-cap)"
```

Do these tasks:

1. In the ConfigMap `coredns` in `kube-system`, enable the `log` plugin so that it logs only denied answers (the `denial` class of the plugin: NXDOMAIN and NODATA answers). The `reload` plugin loads the change by itself, which can take up to about two minutes.
2. In the ConfigMap `edge-envoy` in `starfleet`, change the access log to a JSON format that includes the client address without the port, the method, the path and the response code. Restart the Deployment `edge` so the proxy uses it.
3. Create the ConfigMap `audit-report` in `starfleet` with these keys:
   - `dns-client-ip`: the pod IP of the client whose queries CoreDNS answered with NXDOMAIN.
   - `http-denied-client-ip`: the pod IP of the client that `edge` answers with the status 403.
   - `http-denied-path`: the path of those denied requests.

Read all values from the logs and the cluster, not from the workload manifests. Do not delete or change any workload other than the restart of `edge`.
