# Summary

Envoy writes its access log through an access logger in the `access_log` list of the HTTP connection manager. The logger `envoy.access_loggers.stdout` writes to standard output, so `kubectl logs` shows the lines. A line is written when the request ends. Requests that the proxy answers itself, such as a direct response with the status 403, still appear in the log.

The default text format does not hold the address of the client. It prints the `X-Forwarded-For` header, which is a dash when the client connects directly. For an audit, you write your own format from command operators: `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` for the address of the connected client, `%REQ(:METHOD)%` and `%REQ(:PATH)%` for the method and the path, and `%RESPONSE_CODE%` for the status. The response flags, such as `UF` and `UH`, tell why a request failed when the status alone does not.

A `json_format` map writes one JSON object per request, with the field names you choose, so a tool can filter it. In this setup, Envoy reads its configuration only when it starts, so a changed ConfigMap needs a rolling restart. With `jq`, `-R` and `fromjson?` skip the lines that are not JSON. The values are strings, so a status is compared as `"403"`.

- A dash in the forwarded-for field means that no header was sent.
- The downstream remote address can be a load balancer, not the user.
- Match the client address with the pod list to name the sender.

<!-- astrona:playground:destroy -->
