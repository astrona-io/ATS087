# Proxy, Conntrack And Saturation Metrics (Playground)

- **Slug:** ats-087-playground-010-03
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with Prometheus, node-exporter and CoreDNS metrics, and the example workloads in `starfleet`: the `files` web server, the `fetcher` client and the `shuttle` pod with curl.

## Run it

```sh
astrona run -c sections/section-010/module-03/playground
astrona destroy ats-087-playground-010-03
```
