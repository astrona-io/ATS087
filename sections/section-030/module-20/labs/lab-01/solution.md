---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Add The Client Address To Gateway Access Logs: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-02-01)"
```

## Step 1: Read the current access log

The access log entry in the configuration has no format, so Envoy uses its default text format. The default format prints the method, path, status and timing, but not the client address.

```sh
kubectl -n starfleet logs deployment/edge --tail=5
```

## Step 2: Change the log format

Open the ConfigMap and replace the `typed_config` of the access logger. Add a `log_format` with a `json_format` map. Each value is a command operator that Envoy fills in for every request.

```sh
kubectl -n starfleet edit configmap edge-envoy
```

The access logger block must look like this. Keep the indentation of the surrounding file.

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

## Step 3: Restart the proxy and read the log

Envoy reads this file at start, so restart the Deployment.

```sh
kubectl -n starfleet rollout restart deployment/edge
kubectl -n starfleet rollout status deployment/edge
```

Wait about ten seconds, then print the lines with the status 403:

```sh
kubectl -n starfleet logs deployment/edge --tail=50 | grep 403
```

Each line is a JSON object. The `client` field holds the pod IP of `drifter` in `outpost`, and the `path` field holds `/admin`. Compare the address with the pod IP:

```sh
kubectl -n outpost get pod drifter -o jsonpath='{.status.podIP}'
```

## Step 4: Save the report

Replace the placeholder with the pod IP and save this as `access-audit.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: access-audit
  namespace: starfleet
data:
  denied-client-ip: <POD_IP>
  denied-path: /admin
  denied-status: "403"
```

Apply it:

```sh
kubectl apply -f access-audit.yaml
```

Submit with `astrona submit -c sections/section-030/module-20/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-030-02-01`.

## Common pitfalls

> [!WARNING]
> Without the restart the proxy still writes the old text format. Quote the command operators in YAML, because a value that starts with `%` is not valid unquoted. Use `DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT` for the address: the version with the port changes with every connection and makes grouping by client impossible.
