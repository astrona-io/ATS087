# Find And Count The Denied Requests In The Proxy Log — Solution

You solve this lab by reading the pod, its log directory on the node and its log, then writing one report ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Find the running `edge` pod and a few lines of its log:

```sh
kubectl -n starfleet-087-030-03-01 get pods -l app=edge
kubectl -n starfleet-087-030-03-01 logs deployment/edge --tail=5
```

Each request line has the request in double quotes, followed by the response code. The denied requests show `"GET /admin HTTP/1.1" 403`.

## Step 2: read the UID of the pod (check `edge-pod-uid-recorded`)

The UID is a unique ID the API server gives each pod. A new pod with the same name gets a new UID:

```sh
EDGE_POD=$(kubectl -n starfleet-087-030-03-01 get pods -l app=edge -o jsonpath='{.items[0].metadata.name}')
EDGE_UID=$(kubectl -n starfleet-087-030-03-01 get pod "$EDGE_POD" -o jsonpath='{.metadata.uid}')
echo "$EDGE_POD $EDGE_UID"
```

## Step 3: find the log directory on the node (check `log-directory-recorded`)

The kubelet keeps the logs of each pod under `/var/log/pods`, in one directory per pod named `<namespace>_<pod-name>_<pod-uid>`. The node of this lab is a container on your machine. List the directory inside it, with `docker exec` or `podman exec`:

```sh
docker exec astro-ats-087-lab-030-03-01-control-plane ls /var/log/pods | grep edge
```

The directory holds one folder per container, `envoy`, with one file per container start, `0.log`. The full path of the pod directory is `/var/log/pods/` followed by the name you just found.

## Step 4: count the denied requests (check `denied-count-recorded`)

Count the lines with the response code 403 right after the quoted request:

```sh
DENIED=$(kubectl -n starfleet-087-030-03-01 logs "$EDGE_POD" -c envoy | grep -c '" 403 ')
echo "$DENIED"
```

The log grows every few seconds, so a later count is higher. Any count you take now stays correct, because the log only gets longer.

## Step 5: write the report (checks `log-directory-recorded`, `edge-pod-uid-recorded` and `denied-count-recorded`)

```sh
kubectl -n starfleet-087-030-03-01 create configmap log-report \
  --from-literal=log-directory="/var/log/pods/starfleet-087-030-03-01_${EDGE_POD}_${EDGE_UID}" \
  --from-literal=edge-pod-uid="$EDGE_UID" \
  --from-literal=denied-count="$DENIED"
```

## Step 6: test the report

Check that the directory in the report exists on the node:

```sh
kubectl -n starfleet-087-030-03-01 get configmap log-report -o yaml
docker exec astro-ats-087-lab-030-03-01-control-plane ls "/var/log/pods/starfleet-087-030-03-01_${EDGE_POD}_${EDGE_UID}"
```

The second command must list the folder `envoy`.

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Do not restart the `edge` pod. A new pod has a new name and UID, so the directory and the UID in your report would point at a pod that no longer exists.
>
> Do not record `/var/log/containers` or the path of the `0.log` file. The task asks for the directory of the pod under `/var/log/pods`.
>
> Do not count every line that contains `403`. A byte count or a time can also contain those digits; count the response code after the quoted request.
