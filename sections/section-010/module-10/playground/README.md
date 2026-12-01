# Network Metrics From Nodes And Pods (Playground)

- **Slug:** ats-087-playground-010-01
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with Prometheus and node-exporter in `monitoring`, and the example workloads in `starfleet`: the `files` web server, the `fetcher` client that downloads a 2 MiB file and queries a name that does not exist, and the `shuttle` pod with curl.

## Run it

```sh
astrona run -c sections/section-010/module-10/playground
astrona destroy ats-087-playground-010-01
```
