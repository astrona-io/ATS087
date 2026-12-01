# Auditing Network Flows With Hubble (Playground)

- **Slug:** ats-087-playground-030-05
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Two-node kind cluster with Cilium 1.21.0-pre.4, Hubble, Hubble Relay, Hubble UI and the Hubble metrics drop, tcp, flow and icmp; Prometheus in `monitoring`; the `probe` web server and the `fetcher` client in `starfleet`; the `drifter` client in `outpost`, whose calls the `probe-ingress` NetworkPolicy drops.

Cilium needs a container engine that runs as root, because the agent mounts the BPF file system.

## Run it

```sh
astrona run -c sections/section-030/module-50/playground
astrona destroy ats-087-playground-030-05
```
