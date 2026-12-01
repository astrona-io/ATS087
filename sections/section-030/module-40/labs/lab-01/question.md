---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Trace One Denied Request Through The Proxy Log

Solve this question on: `terminal`

The security team asks for proof that a request to `/admin` is denied and logged with an identifier that they can search for. You send one request with your own identifier and record what the proxy log says about it.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-030-04-01)"
```

From the pod `drifter` in the namespace `outpost`, send one request to `http://edge.starfleet.svc.cluster.local:8080/admin` with the header `x-request-id: audit-ats087-0001`.

Then create the ConfigMap `audit-record` in the namespace `starfleet` with these keys:

1. `request-id`: the identifier that you sent.
2. `request-path`: the path of the request, as the `edge` log shows it.
3. `response-code`: the response code of that request, as the `edge` log shows it.

Read the path and the code from the log, do not assume them.
