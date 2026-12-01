# Log Only Failed DNS Lookups

The pod `fetcher` in namespace `starfleet-087-030-01-02` keeps asking the cluster DNS server for a name that does not exist, between many lookups that succeed. CoreDNS logs nothing yet. The security team wants a small DNS log that holds only the failed lookups, and the address of the pod that causes them.

1. In the ConfigMap `coredns` (namespace `kube-system`), enable the `log` plugin for the `denial` class only, so the log holds NXDOMAIN and NODATA answers and no successful queries.
2. Make sure the CoreDNS logs show the NXDOMAIN answers to the pod that asks for the missing name.
3. Create the ConfigMap `denial-audit` in `starfleet-087-030-01-02` with the key `client-ip`: the pod IP that gets the NXDOMAIN answers, read from the CoreDNS log.

Do not delete or restart any workload, and keep every other plugin of the Corefile as it is.
