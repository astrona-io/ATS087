# Log Rotation And Log Loss

A log file grows without limit if nothing stops it, and a full disk stops the whole node. So the kubelet rotates log files: it closes a full file, starts a new one and removes the oldest. That protects the node, but it also deletes lines that an audit may need later.

On this page, you read the two rotation limits of your playground and learn the events that remove a log without any warning.

## The two limits

Two fields in the kubelet configuration control rotation:

- `containerLogMaxSize`: the size at which the kubelet rotates a log file. The default is `10Mi`.
- `containerLogMaxFiles`: the number of files the kubelet keeps for one container. The default is `5`.

With the defaults, a container keeps at most about 50 MiB of log. A container that writes fast can fill that in minutes, and then its oldest lines are gone.

## When logs are lost

Rotation is only one way to lose a log. These events remove log lines too:

- **The pod is deleted or evicted.** The kubelet removes the log directory together with the pod.
- **The container restarts.** The kubelet keeps the log of the current container and of the last terminated one. Logs of older restarts are removed.
- **The node is replaced or scaled away.** Every file on the node disappears with it.
- **A busy container passes the limits.** Rotation removes the oldest lines.

None of these events produce an error. The log is simply not there when you look for it.

For an audit, this means that the file on the node is not an archive. A record of who was denied access last week must leave the node and go to a store that has its own retention.

## Checking the limits on the node

Read the rotation limits from the kubelet configuration on the playground node:

```sh
docker exec astro-ats-087-playground-030-03-control-plane grep -i containerLog /var/lib/kubelet/config.yaml
```

If the command prints nothing, the fields are not set and the kubelet uses its defaults. Then compare the size of the proxy log file with the limit:

```sh
docker exec astro-ats-087-playground-030-03-control-plane sh -c 'ls -l /var/log/pods/starfleet_edge-*/*/'
```

In a new playground, `0.log` is far below 10 MiB. It grows by one line for each request that `edge` handles.

You now know why a file on the node cannot be the only copy of an audit log. The open question is how the lines get off the node before they disappear.

## Common pitfalls

> [!WARNING]
> Do not assume that every line since the start of the container is still there. A fast writer loses its oldest lines first, and the kubelet does not warn you. `--previous` works only for the last terminated instance of a container, not for older restarts.
