# Prerequisites

- The `astrona` command-line tool, installed and working.
- A container engine that kind can use (Podman or Docker) with about 3 GiB of free memory.
- `kubectl`.
- Basic knowledge of Pods, Deployments, Services and namespaces.

The lab starts a single-node kind cluster (Kubernetes v1.35.0) and creates the example workloads. Single-node kind cluster with Prometheus and node-exporter in `monitoring`, and the example workloads in `starfleet`: the `files` web server, the `fetcher` client that downloads a 2 MiB file and queries a name that does not exist, and the `shuttle` pod with curl.
