# Enable And Read CoreDNS Query Logs — Solution

You solve this lab with one change to the Corefile and one report ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the Corefile and find the client pod and its address:

```sh
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'
kubectl -n starfleet-087-030-01-01 get pods -o wide
```

The server block `.:53 { ... }` lists the plugins CoreDNS runs for every query. There is no `log` line, so CoreDNS writes nothing about the queries it answers.

## Step 2: enable the log plugin (check `log-plugin-enabled`)

Open the ConfigMap in your editor:

```sh
kubectl -n kube-system edit configmap coredns
```

Add one line with the word `log` right below `errors`, with the same indent, and save:

```text
    errors
    log
```

The `log` plugin writes one line per query to the standard output of the CoreDNS pods. You do not restart CoreDNS: the kubelet updates the mounted Corefile and the `reload` plugin loads it. This takes up to about two minutes. Watch for the reload message:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=20 --prefix=false
```

## Step 3: find a name answered with NXDOMAIN (check `nxdomain-name-recorded`)

Each log line starts with `[INFO]`, then the client address and port, then the question in double quotes, then the answer code. Search for the NXDOMAIN answers to `fetcher`'s name:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=500 --prefix=false | grep NXDOMAIN | grep nosuch
```

The question part reads `"A IN <name> udp ..."` or `"AAAA IN <name> udp ..."`. The pod looked up the short name `nosuch`, and its resolver added each search domain of the pod in turn, so you see full names that end with a dot, such as `nosuch.starfleet-087-030-01-01.svc.cluster.local.`. Pick one of them and keep the trailing dot.

## Step 4: record the client and write the report (checks `nxdomain-name-recorded` and `client-ip-recorded`)

The address at the start of the NXDOMAIN lines is the pod IP of `fetcher`. Compare it with the pod itself:

```sh
FETCHER_IP=$(kubectl -n starfleet-087-030-01-01 get pods -l app=fetcher -o jsonpath='{.items[0].status.podIP}')
echo "$FETCHER_IP"
```

Write both values into the report. Replace the name with the one you found in Step 3:

```sh
kubectl -n starfleet-087-030-01-01 create configmap dns-audit \
  --from-literal=nxdomain-name=nosuch.starfleet-087-030-01-01.svc.cluster.local. \
  --from-literal=client-ip="$FETCHER_IP"
```

## Step 5: test the report

Read the report back and find its name in the log once more:

```sh
kubectl -n starfleet-087-030-01-01 get configmap dns-audit -o yaml
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=500 --prefix=false | grep NXDOMAIN | grep -F "$FETCHER_IP:"
```

The name in `nxdomain-name` must appear in one of those lines, and `client-ip` must equal the address at the start of them.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Do not restart or delete the CoreDNS pods to speed up the reload. The task forbids it, and the `reload` plugin picks up the change by itself.
>
> Do not drop the trailing dot of the name. The log prints the full name with the dot, and the check looks for exactly that text.
>
> Do not record the address of a CoreDNS pod or the Service address `10.96.0.10`. The client is the pod that asked, `fetcher`.
