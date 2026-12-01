---
exam_objectives:
- Auditing Traffic with Logs
---
# Starting Environment

CoreDNS runs in `kube-system` with the labels `k8s-app=kube-dns`. Its configuration is the `Corefile` key of the ConfigMap `coredns`, and its `reload` plugin loads a changed Corefile by itself. The Corefile has no `log` plugin.

The namespace `starfleet-087-030-cap` runs the web server `probe`, the client `fetcher` and the Envoy proxy `edge`. Every few seconds `fetcher` asks for the short name `nosuch`, which does not exist, and then sends a request to `edge`. The Deployment `edge` has one replica and reads its configuration from the key `envoy.yaml` of the ConfigMap `edge-envoy` only when it starts. It answers every path that starts with `/admin` with the status 403 and logs each request in the default text format. The namespace `outpost-087-030-cap` runs the client pod `drifter`, which sends requests to `edge` every few seconds. The ConfigMap `audit-report` does not exist.
