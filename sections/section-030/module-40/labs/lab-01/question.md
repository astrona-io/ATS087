# Trace One Denied Request Through The Proxy Log

The security team asks for proof that a request to `/admin` through the Envoy proxy `edge` in namespace `starfleet-087-030-04-01` is denied and logged with an ID they can search for.

1. From the pod `drifter` in `outpost-087-030-04-01`, send one request to `http://edge.starfleet-087-030-04-01.svc.cluster.local:8080/admin` with the header `x-request-id: audit-ats087-0001`, then create the ConfigMap `audit-record` in `starfleet-087-030-04-01` with the key `request-id` set to that ID.
2. Add the key `response-code` to `audit-record`: the response code of that request, as the `edge` log shows it.
3. Add the key `request-path` to `audit-record`: the path of that request, as the `edge` log shows it.

Read the code and the path from the log line of your request. Do not change, restart or delete any workload.
