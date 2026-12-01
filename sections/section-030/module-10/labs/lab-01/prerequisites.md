# Prerequisites

- The `astrona` command-line tool, installed and working.
- A container engine that kind can use (Podman or Docker) with about 3 GiB of free memory.
- `kubectl`.
- Basic knowledge of Pods, Deployments, Services and namespaces.

The lab starts a single-node kind cluster (Kubernetes v1.35.0) and creates the example workloads. Single-node kind cluster with the `probe` web server, the `edge` Envoy proxy and the `fetcher` client in `starfleet`, and the `drifter` client in `outpost`.
