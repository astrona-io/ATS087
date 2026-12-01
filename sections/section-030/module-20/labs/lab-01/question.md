# Add The Client Address To Gateway Access Logs

The Envoy proxy `edge` in namespace `starfleet-087-030-02-01` denies some client with the status 403. Its access log uses the default text format, which has no client address, and the security team needs that address in a format a log tool can parse.

1. Change the access log of `edge` (ConfigMap `edge-envoy`) so the proxy writes one JSON object per request with the client address without the port, the method, the path and the response code, and make the running proxy use it.
2. Create the ConfigMap `access-audit` in `starfleet-087-030-02-01` with the key `denied-client-ip`: the address of the client that `edge` answers with 403, read from the new log.
3. Add the keys `denied-path` and `denied-status` to `access-audit`: the path and the response code of those denied requests.

Do not delete any workload and do not change the routes or the listener port of `edge`.
