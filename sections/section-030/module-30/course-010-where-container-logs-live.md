# Where Container Logs Live

When you run `kubectl logs`, the lines seem to come from the pod. In fact, they come from a file on the node. To know how long a log lasts and how a collector can read it, you first need to know where that file is.

On this page, you follow a log line from the application to the file on the node and back to `kubectl logs`.

## The path of a log line

An application writes its log to two streams: standard output and standard error. The container runtime, for example containerd, reads both streams of every container and writes them to a file on the node. The kubelet, the agent that runs pods on the node, chooses the directory for each pod.

The file has this path:

```text
/var/log/pods/<namespace>_<pod-name>_<pod-uid>/<container-name>/<restart-count>.log
```

The directory `/var/log/containers` holds a symbolic link to each of these files. A link has this name:

```text
<pod-name>_<namespace>_<container-name>-<container-id>.log
```

Log collectors usually read `/var/log/containers`, because the name of each link already says which pod, namespace and container the lines belong to.

![Diagram: the path of a container log line on a node](images/container-log-path.svg)

The drawing shows the line going from the `edge` container through containerd into a file on the node, where both `kubectl logs` and a collector read it, and only the collector's copy outlives the file.

## The file format

The Container Runtime Interface (CRI), the interface between the kubelet and the container runtime, sets the format of each line. A line has four parts:

1. a timestamp, added by the runtime;
2. the stream, `stdout` or `stderr`;
3. a flag, `F` for a full line or `P` for a partial line that continues on the next one;
4. the message, exactly as the application wrote it.

## kubectl logs

`kubectl logs` asks the API server for the log. The API server asks the kubelet on the node, and the kubelet reads the file. These options are the ones you use most:

- `--tail=N`: only the last N lines.
- `--since=10m`: only the lines from the last 10 minutes.
- `--timestamps`: add the timestamp of each line.
- `--previous`: the log of the last terminated instance of the container.
- `-l app=edge --prefix`: the logs of all pods with a label, with the pod name in front of each line.

## Finding the file on the node

Now find the log of the proxy, first through `kubectl` and then on the node. Read the last access log lines with their timestamps:

```sh
kubectl -n starfleet logs deployment/edge --tail=5 --timestamps
```

Each line starts with a timestamp that `kubectl` adds, followed by the access log line of Envoy. The UID of the pod is part of the path on the node, so read it next:

```sh
kubectl -n starfleet get pod -l app=edge -o jsonpath='{.items[0].metadata.uid}'
```

The node of a `kind` cluster is a container on your machine, named `astro-ats-087-playground-030-03-control-plane`. List the log directory inside it. Use `docker exec` or `podman exec`, depending on your container engine:

```sh
docker exec astro-ats-087-playground-030-03-control-plane ls /var/log/pods
```

Find the directory whose name has `starfleet_edge` and the UID you just read. Inside, there is one directory per container, and in it the files `0.log`, `1.log` and so on, one per restart of the container.

You now know where a log line is stored and how `kubectl logs` reaches it. The next question is how long the line stays there.

## Common pitfalls

> [!WARNING]
> `kubectl logs` shows only the log of a running container, or of the last terminated one with `--previous`. It cannot show a pod that was deleted. The directory name in `/var/log/pods` holds the pod UID, so a new pod with the same name gets a new directory.
