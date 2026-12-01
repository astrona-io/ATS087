---
exam_objectives:
- Auditing Traffic with Logs
---
# Starting Environment

The cluster has a single node, `astro-ats-087-lab-030-03-01-control-plane`, which runs as a container on your machine. You reach its shell with `docker exec` or `podman exec`, depending on your container engine.

The namespace `starfleet-087-030-03-01` runs the web server `probe`, the client `fetcher` and the Envoy proxy `edge`. The Deployment `edge` has one replica with one container, `envoy`. Its access log uses the default text format and answers every path that starts with `/admin` with the status 403. The namespace `outpost-087-030-03-01` runs the client pod `drifter`, which asks `edge` for `/admin` every few seconds. The ConfigMap `log-report` does not exist.
