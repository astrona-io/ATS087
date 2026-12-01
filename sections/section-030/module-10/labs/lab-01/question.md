# Enable And Read CoreDNS Query Logs

The pod `fetcher` in namespace `starfleet-087-030-01-01` keeps asking the cluster DNS server for a name that does not exist. CoreDNS logs no queries yet, and the security team wants to know which names fail and which pod asks for them.

1. Enable the `log` plugin in the server block of the Corefile in the ConfigMap `coredns` (namespace `kube-system`).
2. Create the ConfigMap `dns-audit` in `starfleet-087-030-01-01` with the key `nxdomain-name`: one name that the CoreDNS logs show answered with NXDOMAIN to `fetcher`, written as the log prints it, with the trailing dot.
3. Add the key `client-ip` to `dns-audit`: the pod IP address of `fetcher`, the client that sent those queries.

Do not delete or restart any workload, and keep every other plugin of the Corefile as it is.
