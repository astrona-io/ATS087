# Golden Signals, SLO Alerts And Alertmanager (Playground)

- **Slug:** ats-087-playground-010-04
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with Prometheus, node-exporter and CoreDNS metrics, and the example workloads in `starfleet`: the `files` web server, the `fetcher` client and the `shuttle` pod with curl. Prometheus loads its rules from the ConfigMap `prometheus-rules`.

## Run it

```sh
astrona run -c sections/section-010/module-04/playground
astrona destroy ats-087-playground-010-04
```
