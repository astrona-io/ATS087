# Prerequisites

- The `astrona` command-line tool, installed and working.
- A container engine that kind can use (Podman or Docker) with about 3 GiB of free memory.
- `kubectl`, and `jq` for the checks.
- Basic knowledge of Pods, Deployments, Services and namespaces.

The lab starts a single-node kind cluster (Kubernetes v1.35.0) and creates the example workloads. Single-node kind cluster with Jaeger in `monitoring` and the example workloads in `starfleet`: the Envoy proxies `edge` and `backend-proxy`, the `probe` HTTP server, the `caller` client that sends requests in a loop, and the `shuttle` pod with curl.
