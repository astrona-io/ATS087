# Access Logs For Traffic Auditing (Playground)

- **Slug:** ats-087-playground-030-02
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with the `probe` web server, the `edge` Envoy proxy and the `fetcher` client in `starfleet`, and the `drifter` client in `outpost`.

## Run it

```sh
astrona run -c sections/section-030/module-20/playground
astrona destroy ats-087-playground-030-02
```
