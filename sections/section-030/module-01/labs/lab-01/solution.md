---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Enable And Read CoreDNS Query Logs: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-01-01)"
```

## Step 1: Add the log plugin

Print the current Corefile and look at the server block that starts with `.:53`.

```sh
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}'
```

Open the ConfigMap and add a line with only `log` below the line `errors`. Keep the rest of the Corefile as it is.

```sh
kubectl -n kube-system edit configmap coredns
```

The `reload` plugin checks the Corefile periodically and loads the new version without a restart. CoreDNS logs a reload message when it does. Wait a minute or two, then continue.

## Step 2: Read the NXDOMAIN lines

Each log line has the fields client address and port, query ID, the quoted query (type, class, name, protocol, size, flags), the response code, response flags, response size and duration. Filter on the response code:

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=200 --prefix=false | grep NXDOMAIN
```

The names that start with `nosuch` are the failed queries. The part before the first dash of each line is the client address and port. Several names appear for one lookup, because the resolver of the pod tries each entry of its search path in turn.

## Step 3: Find the pod behind the address

The address in the log line is the pod IP of the client. Read the pod IP of `fetcher` and compare.

```sh
kubectl -n starfleet get pod -l app=fetcher -o jsonpath='{.items[0].status.podIP}'
```

## Step 4: Save the report

Use the first NXDOMAIN name that starts with `nosuch` and the pod IP. Replace the two placeholders and save this as `dns-audit.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: dns-audit
  namespace: starfleet
data:
  nxdomain-name: <NAME>
  client-ip: <POD_IP>
```

Apply it:

```sh
kubectl apply -f dns-audit.yaml
```

Submit with `astrona submit -c sections/section-030/module-01/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-030-01-01`.

## Common pitfalls

> [!WARNING]
> CoreDNS runs two pods, and a query goes to either of them, so read the logs of both (use the label, not one pod name). If the log stays empty, the Corefile was not reloaded yet or the `log` line is outside the `.:53` block. A broken Corefile makes CoreDNS keep the old configuration and print an error, so read the logs after each change.
