---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Find And Count The Denied Requests In The Proxy Log: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-03-01)"
```

## Step 1: Get the UID of the pod

```sh
kubectl -n starfleet get pod -l app=edge -o jsonpath='{.items[0].metadata.uid}'
```

## Step 2: Count the denied lines

Envoy writes the response code after the quoted request. The pattern `" 403 ` matches it:

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | grep -c '" 403 '
```

## Step 3: Save the report

The directory is `/var/log/pods`. Replace `<UID>` and `<COUNT>` with your values:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: log-report
  namespace: starfleet
data:
  log-directory: /var/log/pods
  edge-pod-uid: <UID>
  denied-count: '<COUNT>'
```

Save this as `log-report.yaml` after you replace the placeholders, then apply it:

```sh
kubectl apply -f log-report.yaml
```

Submit with `astrona submit -c sections/section-030/module-30/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-030-03-01`.

## Common pitfalls

> [!WARNING]
> The UID is of the pod, not of the Deployment. Count lines that have the 403 code after the request, not lines that only mention `/admin`. Write the count as a quoted string.
