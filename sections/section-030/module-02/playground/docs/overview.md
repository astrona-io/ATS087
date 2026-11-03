# Overview: Access Logs For Traffic Auditing (Playground)

This is a playground, not a lab. It starts a fresh single-node kind cluster (Kubernetes v1.35.0) with the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-030-02)"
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

- Read the log of `edge` with `kubectl -n starfleet logs deployment/edge` and find the lines for the status 403.
- Change the access log in the ConfigMap `edge-envoy` to a JSON format and restart the Deployment.
- Add the fields `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` and `%DURATION%` to the JSON and read them in the new log.
- Compare the pod IP of `drifter` with the client address in the denied requests.
