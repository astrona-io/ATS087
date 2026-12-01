---
exam_objectives:
- Auditing Traffic with Logs
---
# Starting Environment

CoreDNS runs in `kube-system` with the labels `k8s-app=kube-dns`. Its configuration is the `Corefile` key of the ConfigMap `coredns`, and its `reload` plugin loads a changed Corefile by itself. The Corefile has no `log` plugin.

The namespace `starfleet-087-030-01-02` runs the web server `probe`, the client `fetcher` and the Envoy proxy `edge`. Every few seconds `fetcher` asks for the short name `nosuch`, which does not exist, and then sends a request to `edge`, whose name resolves. The namespace `outpost-087-030-01-02` runs the client pod `drifter`, which also sends requests to `edge` every few seconds. The ConfigMap `denial-audit` does not exist.
