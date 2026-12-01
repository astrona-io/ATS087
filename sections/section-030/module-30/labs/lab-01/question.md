---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Find And Count The Denied Requests In The Proxy Log

Solve this question on: `terminal`

The Envoy proxy `edge` in `starfleet` answers requests to `/admin` with status 403. The security team wants to know where the log of that pod lives on the node, and how many denied requests the log shows.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-03-01)"
```

Create the ConfigMap `log-report` in the namespace `starfleet` with these keys:

1. `log-directory`: the directory on the node under which the kubelet stores the logs of all pods.
2. `edge-pod-uid`: the UID of the running `edge` pod.
3. `denied-count`: the number of lines in the `edge` log with the response code 403, as a plain number. The grader accepts any number from 1 up to the live count.

Do not change any workload.
