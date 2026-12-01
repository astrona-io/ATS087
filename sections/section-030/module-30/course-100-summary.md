# Summary

A container log is a file on the node. The container runtime writes the standard output and standard error of each container to `/var/log/pods/<namespace>_<pod>_<uid>/<container>/<n>.log`, and `/var/log/containers` holds a link to each file. Each line has a timestamp, the stream, a full or partial flag and the message. `kubectl logs` reads these files through the API server and the kubelet.

The kubelet rotates a file at `containerLogMaxSize` and keeps `containerLogMaxFiles` files per container. It keeps the log of the current container and of the last terminated one. Logs are lost without warning when the pod is deleted, when the container restarts more than once, when the node goes away and when a busy container passes the limits. So an audit needs a copy outside the node.

A collector, usually a DaemonSet, reads the files through a `hostPath` mount, parses each line, adds the pod metadata and ships the record to a store with its own retention. It keeps its position in each file, so a restart neither repeats nor skips lines.

The audit log of the API server records changes to the cluster. An audit policy sets a level for each matching request, and the first matching rule wins. Secrets belong at the `Metadata` level, so their values never reach the log.

- Defaults: `10Mi` per file and 5 files per container.
- Audit levels: `None`, `Metadata`, `Request`, `RequestResponse`.
- Audit stages: `RequestReceived`, `ResponseStarted`, `ResponseComplete`, `Panic`.

<!-- astrona:playground:destroy -->
