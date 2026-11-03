---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Log Rotation And Log Loss

Log files grow without limit if nobody stops them. The kubelet rotates them, which means it closes a full file and starts a new one, and it removes the oldest files. This part explains the two limits and the situations where logs are lost.

## The two limits

The kubelet configuration has two fields. `containerLogMaxSize` is the size at which a log file is rotated, 10Mi by default. `containerLogMaxFiles` is the number of files kept for one container, 5 by default. With the defaults, a container keeps about 50 MiB of log at most. A container that writes fast can fill these files in minutes, and the oldest lines are then gone.

## When logs are lost

- The pod is deleted or evicted: the kubelet removes the log directory with the pod.
- The container restarts many times: the kubelet keeps the logs of the last restarts only.
- The node is replaced or autoscaled away: all files on it disappear.
- The rotation removes old lines on a busy container.

None of these produce an error. The log is simply not there when you ask.

## Consequences for an audit

For an audit, the node file is not an archive. A record of who was denied access last week must be shipped from the node to a store that has its own retention. The next part explains how.

## Try it

<!-- astrona:playground:renew -->

Read the size and count limits from the kubelet configuration on the node of the playground:

```sh
docker exec astro-ats-087-playground-030-03-control-plane grep -i containerLog /var/lib/kubelet/config.yaml
```

If the fields are not in the file, the kubelet uses its defaults. Then compare the size of the log file of the proxy with the limit:

```sh
docker exec astro-ats-087-playground-030-03-control-plane sh -c 'ls -l /var/log/pods/starfleet_edge-*/*/'
```

The size of `0.log` is far below 10 MiB in a new playground. It grows by one line for each request that `edge` handles.

You now know why a node file cannot be the only copy of an audit log.

## Common pitfalls

> [!WARNING]
> Do not assume that all the lines since the start are still there. A fast writer loses its oldest lines first, and the kubelet does not warn you. Also remember that `--previous` only works for the last terminated instance.
