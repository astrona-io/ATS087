# Summary

CoreDNS, the DNS server of the cluster, reads its configuration from the Corefile. A cluster stores that file in the ConfigMap `coredns` in `kube-system`. The Corefile holds server blocks, and each server block lists the plugins that give CoreDNS its features. CoreDNS runs the plugins in a fixed built-in order, so their order in the file does not matter.

The `log` plugin turns on the query log. With `log` in the server block, CoreDNS writes one line for each query to its standard output, and `kubectl logs` reads it. A line holds the client address and port, the query ID, the record type, the class, the name with a trailing dot, the protocol, the response code, the size of the answer and the time CoreDNS needed.

The client address ties a query to the pod that sent it, but it is not a pod name. You match the address with the pod IP addresses of the cluster, and you also match the time, because a new pod can get the address of a deleted one.

The block form of the `log` plugin has a `class` option with the values `success`, `denial`, `error` and `all`, and `all` is the default. With `class denial`, CoreDNS writes only failed lookups, which keeps the log small. The `log` plugin never changes the answers. The `reload` plugin loads a changed Corefile without a restart, but the ConfigMap update and the reload interval together can take about two minutes.

- Turn on the query log by adding `log` to the server block.
- `NXDOMAIN` lines show names that do not exist and the client that asked for them.
- Wait for the reload before you read new lines, and check the log for reload errors.

<!-- astrona:playground:destroy -->
