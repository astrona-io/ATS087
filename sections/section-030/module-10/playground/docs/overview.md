# Overview: Reading DNS Query Logs (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.37.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-030-01)"
```

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The cluster DNS server. It does not log queries yet |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy. It answers `/admin` with 403 and forwards other paths to `probe`. Its access log uses the default text format |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) |
| `starfleet` | Deployment `fetcher` | Queries the name `nosuch`, which does not exist, and requests `/` from `edge` |
| `outpost` | Pod `drifter` | Requests `/admin` from `edge` in a loop |

## Practice tasks

- Print the Corefile with `kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'` and list its plugins.
- Add the line `log` to the server block, wait for the reload, and read the logs of both CoreDNS pods.
- Count the log lines that end the query part with NXDOMAIN and group them by client address.
- Change the line to `log . { class denial }` written as a block and check that successful answers disappear from the log.
