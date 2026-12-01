# Prerequisites

- The `astrona` command-line tool, installed and working.
- A container engine that kind can use (Podman or Docker) with about 3 GiB of free memory.
- `kubectl` and `jq` (the checks read trace data with `jq`).
- Basic knowledge of Pods, Deployments, Services and namespaces.

The lab starts a single-node kind cluster (Kubernetes v1.35.0) and creates the example workloads. Single-node kind cluster with Jaeger in `monitoring`, and in `starfleet` the `probe` web server, the `backend-proxy` and `edge` Envoy proxies that report traces, the `caller` client and the `shuttle` pod with curl.
