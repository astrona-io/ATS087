# Prerequisites

- The `astrona` command-line tool, installed and working.
- A container engine that kind can use (Podman or Docker) with about 3 GiB of free memory.
- `kubectl`.
- Basic knowledge of Pods, Deployments, Services and namespaces.

The lab starts a single-node kind cluster (Kubernetes v1.35.0) and creates the example workloads. Single-node kind cluster with CoreDNS in `kube-system` and the example workloads: the Envoy proxy `edge` and the HTTP server `probe` in `starfleet`, the `fetcher` client in `starfleet`, and the pod `drifter` in `outpost` that requests `/admin`.
