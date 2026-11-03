---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Where Container Logs Live

An application writes its log to standard output and standard error. The container runtime captures those two streams and writes them to a file on the node. This part follows a log line from the application to the file and to `kubectl logs`.

## The path of a log line

The container runtime, for example containerd, reads the output of each container and writes it to a file. The kubelet, the agent on the node, sets the directory for each pod. The path is `/var/log/pods/<namespace>_<pod-name>_<pod-uid>/<container-name>/<restart-count>.log`. The directory `/var/log/containers` holds symbolic links with the name `<pod-name>_<namespace>_<container-name>-<container-id>.log`. Collectors usually read `/var/log/containers` because the names carry the metadata.

## The file format

The Container Runtime Interface (CRI) fixes the format of each line: a timestamp, the stream (`stdout` or `stderr`), a flag (`F` for a full line, `P` for a partial line) and the message. The runtime adds the timestamp and the stream. The message is exactly what the application wrote.

## kubectl logs

`kubectl logs` asks the API server, which asks the kubelet, which reads the file. Useful options:

- `--tail=N`: the last N lines.
- `--since=10m`: only lines from the last 10 minutes.
- `--timestamps`: add the timestamp of each line.
- `--previous`: the log of the last terminated instance of the container.
- `-l app=edge --prefix`: logs of all pods with a label, each line with the pod name.

## Try it

<!-- astrona:playground:renew -->

Read the access log of the proxy with timestamps:

```sh
kubectl -n starfleet logs deployment/edge --tail=5 --timestamps
```

Each line starts with a timestamp that `kubectl` adds, then the access log line of Envoy. Now get the UID of the pod, which is part of the path on the node:

```sh
kubectl -n starfleet get pod -l app=edge -o jsonpath='{.items[0].metadata.uid}'
```

List the log directory inside the node container of the kind cluster. The node container has the name `astro-ats-087-playground-030-03-control-plane`; use `docker exec` or `podman exec`, depending on your container engine:

```sh
docker exec astro-ats-087-playground-030-03-control-plane ls /var/log/pods
```

Find the directory whose name has `starfleet_edge` and the UID. The files inside are named `0.log`, `1.log` and so on, one per restart of the container.

You now know where a log line is stored. The next question is how long it stays there.

## Common pitfalls

> [!WARNING]
> `kubectl logs` shows only the current file of a running container, or the previous container with `--previous`. It cannot show a pod that was deleted. A pod name in `/var/log/pods` also holds the UID, so a new pod with the same name has another directory.
