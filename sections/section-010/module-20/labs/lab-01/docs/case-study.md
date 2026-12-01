---
exam_objectives:
- Analyzing Network Health Using Metrics
---
# Starting Environment

The namespace `monitoring-087-010-02-01` runs the Deployment `prometheus` with the Service `prometheus` on port 9090 and the DaemonSet `node-exporter` on port 9100. Prometheus scrapes itself, node-exporter, the cAdvisor metrics of the kubelet (through the API server) and CoreDNS on port 9153, every 15 seconds. It reads its rule files from the ConfigMap `prometheus-rules` and was started with `--web.enable-lifecycle`, so an HTTP POST to `/-/reload` makes it read its files again. The browser tab **Prometheus** shows its web interface.

The namespace `starfleet-087-010-02-01` runs the Deployment `files` (nginx with a 2 MiB file at `/blob`) and its Service `files`, the Deployment `fetcher`, which downloads that file every two seconds and asks for the name `nosuch`, which does not exist, and the pod `shuttle`, which has `curl`. The ConfigMap `prometheus-rules` holds one rule group, `starfleet-baseline`, with the recording rule `job:up:count`. CoreDNS in `kube-system` answers every query of `fetcher` for `nosuch` with NXDOMAIN.
