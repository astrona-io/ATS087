# Reading DNS Query Logs (Playground)

- **Slug:** ats-087-playground-030-01
- **Type:** Astrona playground. A clean environment with no task and no grading. UNTESTED: static checks only.

Single-node kind cluster with the `probe` web server, the `edge` Envoy proxy and the `fetcher` client in `starfleet`, and the `drifter` client in `outpost`.

## Run it

```sh
astrona run -c sections/section-030/module-10/playground
astrona destroy ats-087-playground-030-01
```
