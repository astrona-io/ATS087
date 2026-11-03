# Collecting Logs From Nodes And Pods (Playground)

- **Slug:** ats-087-playground-030-03
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with CoreDNS in `kube-system` and the example workloads: the Envoy proxy `edge` and the HTTP server `probe` in `starfleet`, the `fetcher` client in `starfleet`, and the pod `drifter` in `outpost` that requests `/admin`.

## Run it

```sh
astrona run -c sections/section-030/module-03/playground
astrona destroy ats-087-playground-030-03
```
