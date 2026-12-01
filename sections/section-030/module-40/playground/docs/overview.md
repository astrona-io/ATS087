# Overview: Analysing Logs And Correlating With Traces (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.35.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-030-04)"
```

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | Deployment `coredns` | The cluster DNS server |
| `starfleet` | Deployment `edge` and Service `edge` (port 8080) | An Envoy proxy. It answers `/admin` with 403 and forwards other paths to `probe`. Its access log uses the default text format |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A small HTTP server (podinfo) |
| `starfleet` | Deployment `fetcher` | Queries the name `nosuch`, which does not exist, and requests `/` from `edge` |
| `outpost` | Pod `drifter` | Requests `/admin` from `edge` in a loop |

## Practice tasks

- Count the access log lines of `edge` by response code with `kubectl -n starfleet logs deployment/edge --tail=2000 | awk -F'"' '{print $3}' | awk '{print $1}' | sort | uniq -c`.
- Send a request with your own `x-request-id` header from `drifter` and find the line in the `edge` log.
- Find the line for the same request in the log of `probe`, if it logs the header.
- Write down which fields an audit record needs: who, what, when and the result.
