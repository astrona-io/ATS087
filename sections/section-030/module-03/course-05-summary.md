---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Summary

A container log is a file on the node. The container runtime writes the standard output and the standard error of each container to `/var/log/pods/<namespace>_<pod>_<uid>/<container>/<n>.log`, and the kubelet links the files into `/var/log/containers`. Each line has a timestamp, the stream, a flag and the message. `kubectl logs` reads these files through the kubelet.

The kubelet rotates the files at `containerLogMaxSize` and keeps `containerLogMaxFiles` of them. Logs are lost when the pod is deleted, when the container restarts often, when the node goes away, and when a busy container passes the limits. For this reason, an audit needs a copy outside the node.

A collector, usually a DaemonSet, reads the files with a `hostPath` mount, parses the lines, adds the pod metadata and ships them to a store. It keeps its position, so a restart does not repeat or skip lines.

The audit log of the API server records changes to the cluster. The policy sets a level for each matching request, and the first matching rule wins. Secrets need the `Metadata` level.

- Log path: `/var/log/pods/<namespace>_<pod>_<uid>/<container>/<n>.log`.
- Defaults: 10Mi per file and 5 files per container.
- Audit levels: `None`, `Metadata`, `Request`, `RequestResponse`.

<!-- astrona:playground:destroy -->
