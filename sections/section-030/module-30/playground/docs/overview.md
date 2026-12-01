# Overview: Collecting Logs From Nodes And Pods (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.37.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-030-03)"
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

- Read the last 20 lines of `edge` with `kubectl -n starfleet logs deployment/edge --tail=20 --timestamps`.
- Find the pod UID with `kubectl -n starfleet get pod -l app=edge -o jsonpath='{.items[0].metadata.uid}'`.
- List `/var/log/pods` inside the node container and find the directory of the `edge` pod.
- Read the `containerLogMaxSize` field from the kubelet configuration with `kubectl -n kube-system get configmap kubelet-config -o yaml`, if the ConfigMap exists.
