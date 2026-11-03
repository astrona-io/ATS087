# Locating Latency In A Request Path (Playground)

- **Slug:** ats-087-playground-020-02
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with Jaeger in `monitoring`, and in `starfleet` the `probe` web server, the `backend-proxy` and `edge` Envoy proxies that report traces, the `caller` client and the `shuttle` pod with curl.

## Run it

```sh
astrona run -c sections/section-020/module-02/playground
astrona destroy ats-087-playground-020-02
```
