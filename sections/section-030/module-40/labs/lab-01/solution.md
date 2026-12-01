---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Trace One Denied Request Through The Proxy Log: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-04-01)"
```

## Step 1: Send the request

```sh
kubectl -n outpost exec drifter -- curl -s -o /dev/null -H 'x-request-id: audit-ats087-0001' http://edge.starfleet.svc.cluster.local:8080/admin
```

## Step 2: Find the line

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | grep audit-ats087-0001
```

The line holds the quoted method and path, the response code right after it, and the identifier in the quoted field.

## Step 3: Save the record

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: audit-record
  namespace: starfleet
data:
  request-id: audit-ats087-0001
  request-path: /admin
  response-code: '403'
```

Save this as `audit-record.yaml` and apply it:

```sh
kubectl apply -f audit-record.yaml
```

Submit with `astrona submit -c sections/section-030/module-40/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-030-04-01`.

## Common pitfalls

> [!WARNING]
> Send the request before you submit, or the log has no line with the identifier. The log shows only the last lines, so run the check soon after the request. Quote `403` in YAML.
