# Context Propagation Through Applications And Proxies (Playground)

- **Slug:** ats-087-playground-020-04
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with Jaeger in `monitoring` and the example workloads in `starfleet`: the Envoy proxies `edge` and `backend-proxy`, the `probe` HTTP server, the `caller` client that sends requests in a loop, and the `shuttle` pod with curl.

## Run it

```sh
astrona run -c sections/section-020/module-04/playground
astrona destroy ats-087-playground-020-04
```
