---
exam_objectives:
- Auditing Traffic with Logs
---
# Starting Environment

The namespace `starfleet-087-030-04-01` runs the web server `probe`, the client `fetcher` and the Envoy proxy `edge`, reached through the Service `edge` on port 8080. The proxy answers every path that starts with `/admin` with the status 403 and sends every other request to `probe`. Its stdout access log uses the default text format, which prints the `x-request-id` header of each request in double quotes. The proxy is not set up as the edge of the network, so it keeps an `x-request-id` that a client sends.

The namespace `outpost-087-030-04-01` runs the client pod `drifter`, which has `curl` and asks `edge` for `/admin` every few seconds. The ConfigMap `audit-record` does not exist.
