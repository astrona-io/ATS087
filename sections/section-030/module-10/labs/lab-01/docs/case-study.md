---
exam_objectives:
- Auditing Traffic with Logs
---
# Starting Environment

CoreDNS runs in `kube-system` with the labels `k8s-app=kube-dns`. Its configuration is the `Corefile` key of the ConfigMap `coredns`, and its `reload` plugin loads a changed Corefile by itself. The Corefile has no `log` plugin, so CoreDNS writes no line for a query.

The namespace `starfleet-087-030-01-01` runs the web server `probe`, the Envoy proxy `edge` and the client `fetcher`. Every few seconds `fetcher` asks for the short name `nosuch`, which does not exist, and then sends a request to `edge`. The namespace `outpost-087-030-01-01` runs the client pod `drifter`, which sends requests to `edge`. The ConfigMap `dns-audit` does not exist.
