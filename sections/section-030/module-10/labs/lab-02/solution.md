# Log Only Failed DNS Lookups — Solution

You solve this lab with one change to the Corefile and one report ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the Corefile and find the client pod and its address:

```sh
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'
kubectl -n starfleet-087-030-01-02 get pods -o wide
```

The Corefile has no `log` line, so CoreDNS writes no query log yet.

## Step 2: log only denied DNS answers (check `dns-logs-denials-only`)

The `log` plugin takes a block. The `class` line inside it picks which answers to log: `denial` means NXDOMAIN (the name does not exist) and NODATA (the name exists, but not with that record type). Open the ConfigMap in your editor:

```sh
kubectl -n kube-system edit configmap coredns
```

Add this block right below `errors`, with the same indent, and save:

```text
    errors
    log . {
        class denial
    }
```

You do not restart CoreDNS. The kubelet updates the mounted Corefile and the `reload` plugin loads it, which takes up to about two minutes.

## Step 3: find the client in the CoreDNS log (check `dns-denial-logged`)

Once the Corefile is reloaded, the CoreDNS log shows a line for each denied answer. Each line starts with the client address and port:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=200 --prefix=false | grep NXDOMAIN
```

If no line appears yet, wait 30 seconds and run the command again. The lines show the name `nosuch` with the search domains of the pod added, because a short name is tried with each search domain first. Lookups that succeed, such as the name of the `edge` Service, do not appear.

Compare the address in those lines with the pod IP of `fetcher`:

```sh
FETCHER_IP=$(kubectl -n starfleet-087-030-01-02 get pods -l app=fetcher -o jsonpath='{.items[0].status.podIP}')
echo "$FETCHER_IP"
```

## Step 4: write the report (check `dns-client-recorded`)

```sh
kubectl -n starfleet-087-030-01-02 create configmap denial-audit \
  --from-literal=client-ip="$FETCHER_IP"
```

## Step 5: test the report

Put the report next to one line of the log:

```sh
kubectl -n starfleet-087-030-01-02 get configmap denial-audit -o yaml
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=200 --prefix=false | grep NXDOMAIN | tail -n 1
```

The address in the report must be the address at the start of that line, without the port.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Do not add a plain `log` line next to the block, or use `class all`. Both log the successful queries too, and the audit must see only denied answers.
>
> Do not restart the CoreDNS pods to speed up the reload. The task allows no restart.
>
> Write the pod IP without the port. The log line shows the client as `address:port`, and the port changes with each query.
