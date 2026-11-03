---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Enable And Read CoreDNS Query Logs

Solve this question on: `terminal`

The pod `fetcher` in `starfleet` keeps asking the cluster DNS server for the name `nosuch`, which does not exist. The security team asks which names fail to resolve and which pod asks for them. CoreDNS, the DNS server of the cluster, does not log queries in this cluster yet.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-01-01)"
```

The configuration of CoreDNS is the `Corefile` key of the ConfigMap `coredns` in the namespace `kube-system`. The CoreDNS pods carry the label `k8s-app=kube-dns`.

1. Enable the `log` plugin in the server block of the Corefile, so every query is written to the standard output of the CoreDNS pods. The CoreDNS `reload` plugin picks up the change by itself, which can take up to about two minutes.
2. Read the logs of the CoreDNS pods and find the queries that were answered with NXDOMAIN (the name does not exist).
3. Create the ConfigMap `dns-audit` in the namespace `starfleet` with these keys:
   - `nxdomain-name`: one name that CoreDNS answered with NXDOMAIN to the pod `fetcher`. Use the name as the log prints it, with the trailing dot.
   - `client-ip`: the IP address of the pod `fetcher`, which sent those queries.

Do not delete or restart any workload.
