---
exam_objectives:
- Auditing Traffic with Logs
---
# Starting Environment

The namespace `starfleet-087-030-02-01` runs the web server `probe`, the Envoy proxy `edge` and the client `fetcher`. The Deployment `edge` has one replica and reads its whole configuration from the key `envoy.yaml` of the ConfigMap `edge-envoy`, mounted at `/etc/envoy`. Envoy reads that file only when it starts. The listener on port 8080 answers every path that starts with `/admin` with the status 403 and sends every other request to `probe`. Its stdout access log has no `log_format`, so Envoy uses its default text format.

The namespace `outpost-087-030-02-01` runs the client pod `drifter`. Both clients send requests to the Service `edge` every few seconds. The ConfigMap `access-audit` does not exist.
