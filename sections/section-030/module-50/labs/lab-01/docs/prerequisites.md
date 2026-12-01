---
exam_objectives:
- Auditing Traffic with Logs
---
# Prerequisites

Use a host shell with astrona, kubectl and Helm.

Use a host shell with this lab's private kubeconfig. A kubeconfig is the file that tells kubectl, the Kubernetes command-line tool, which cluster to use and with which credentials. This lab runs in its own cluster, separate from the playground.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-05-01)"
test "$(kubectl config current-context)" = "kind-astro-ats-087-lab-030-05-01" || exit 1
```

Keep this connection for the whole task. Every script of the lab refuses to run against another context.

The `hubble` command-line tool runs inside the Cilium agent pods, so you reach it with `kubectl exec`. Cilium needs a container engine that runs as root, because the agent mounts the BPF file system.
