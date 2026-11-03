---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Summary

An Envoy proxy writes an access log through an access logger on the listener. The logger `envoy.access_loggers.stdout` writes to the standard output, so `kubectl logs` shows the lines. Requests that the proxy answers itself, such as a direct response with the status 403, still appear in the log.

## What you learned

The default text format does not hold the address of the client. It prints the forwarded-for header, which is empty when the client connects directly. For an audit you define your own format with command operators. `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` gives the address of the connected client, `%REQ(:METHOD)%` and `%REQ(:PATH)%` give the method and path and `%RESPONSE_CODE%` gives the status.

A `json_format` map writes one JSON object per request with the field names you choose, so that tools can filter it. Envoy reads its configuration at start, so a changed ConfigMap needs a rollout restart. With `jq`, the option `-R` with `fromjson?` skips lines that are not JSON, and the values are strings, so a status is compared as `"403"`.

- A dash in the forwarded-for field means no header was sent.
- The downstream remote address can be a load balancer, not the user.
- Restart the Deployment after you change the ConfigMap.
- Match the client address with the pod list to name the sender.

<!-- astrona:playground:destroy -->
