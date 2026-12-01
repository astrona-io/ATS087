# Traffic Audit Capstone

An audit needs two kinds of evidence: which pod keeps asking the cluster DNS server for names that do not exist, and which client the Envoy proxy `edge` in namespace `starfleet-087-030-cap` denies. CoreDNS logs nothing yet, and `edge` logs in a text format without the client address.

1. In the ConfigMap `coredns` (namespace `kube-system`), enable the `log` plugin for the `denial` class only, so the log holds NXDOMAIN and NODATA answers and no successful queries.
2. Make sure the CoreDNS logs show the NXDOMAIN answers to the pod that asks for the missing name.
3. In the ConfigMap `edge-envoy`, switch the access log to one JSON object per request with the client address without the port, the method, the path and the response code, and make the running proxy use it.
4. Create the ConfigMap `audit-report` in `starfleet-087-030-cap` with the keys `dns-client-ip` (the pod IP that gets the NXDOMAIN answers) and `http-denied-client-ip` (the pod IP that `edge` answers with 403), both read from the logs.
5. Add the key `http-denied-path` to `audit-report`: the path of those denied requests.

Do not delete any workload, and restart nothing except the Deployment `edge`.
