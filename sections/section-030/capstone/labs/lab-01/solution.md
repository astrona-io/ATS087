---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Traffic Audit Capstone: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-cap)"
```

## Step 1: Log only denied DNS answers

The `log` plugin accepts a block with the option `class`. The class `denial` selects answers with the code NXDOMAIN and answers with no data. Open the ConfigMap:

```sh
kubectl -n kube-system edit configmap coredns
```

Add these lines in the `.:53` block, below `errors`:

```
log . {
    class denial
}
```

The `.` is the name pattern: it matches every zone. Wait one or two minutes for the `reload` plugin.

## Step 2: Switch the proxy to JSON access logs

Open the proxy configuration:

```sh
kubectl -n starfleet edit configmap edge-envoy
```

Replace the access logger block with the one below. The operator `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` prints the address of the client without the port.

```yaml
access_log:
- name: envoy.access_loggers.stdout
  typed_config:
    "@type": type.googleapis.com/envoy.extensions.access_loggers.stream.v3.StdoutAccessLog
    log_format:
      json_format:
        client: "%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%"
        method: "%REQ(:METHOD)%"
        path: "%REQ(:PATH)%"
        status: "%RESPONSE_CODE%"
```

Envoy reads this file only at start, so restart the Deployment:

```sh
kubectl -n starfleet rollout restart deployment/edge
kubectl -n starfleet rollout status deployment/edge
```

## Step 3: Read the evidence

The DNS log has the client address at the start of each line. The proxy log is JSON.

```sh
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=100 --prefix=false | grep NXDOMAIN
kubectl -n starfleet logs deployment/edge --tail=50 | grep 403
```

Compare the addresses with the pod IPs of `fetcher` and `drifter`:

```sh
kubectl -n starfleet get pod -l app=fetcher -o jsonpath='{.items[0].status.podIP}'
kubectl -n outpost get pod drifter -o jsonpath='{.status.podIP}'
```

## Step 4: Save the report

Replace the two placeholders with the pod IPs and save this as `audit-report.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: audit-report
  namespace: starfleet
data:
  dns-client-ip: <FETCHER_IP>
  http-denied-client-ip: <DRIFTER_IP>
  http-denied-path: /admin
```

Apply it:

```sh
kubectl apply -f audit-report.yaml
```

Submit with `astrona submit -c sections/section-030/capstone/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-030-cap`.

## Common pitfalls

> [!WARNING]
> The two clients are different pods: `fetcher` causes the DNS denials and `drifter` causes the HTTP denials. Do not swap them. The `class` option needs the block form of `log`; a line `log . class denial` is not valid. Without the restart of `edge`, the proxy still writes the old text format.
