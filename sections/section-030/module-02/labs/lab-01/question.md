---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Add The Client Address To Gateway Access Logs

Solve this question on: `terminal`

The Envoy proxy `edge` in `starfleet` is the entry point to the web server `probe`. Some client keeps asking for a path that `edge` denies with the status 403. The access log of `edge` is in the default text format, and that format does not print the address of the client. The security team needs the client address in a format that a log tool can parse.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-02-01)"
```

The configuration of `edge` is in the ConfigMap `edge-envoy`. Envoy reads it only when it starts.

1. Change the access log of the listener so that `edge` writes one JSON object per request to the standard output. Include at least the client address without the port, the method, the path and the response code. Restart the Deployment `edge` so the proxy uses the new configuration.
2. Read the log of `edge` and find the requests that were answered with 403.
3. Create the ConfigMap `access-audit` in the namespace `starfleet` with these keys:
   - `denied-client-ip`: the IP address of the client that sends the denied requests.
   - `denied-path`: the path of the denied requests.
   - `denied-status`: the response code of the denied requests.

Do not delete any workload and do not change the routes of `edge`.
