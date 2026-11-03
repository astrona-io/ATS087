---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# JSON Logs For An Audit

A text line is easy to read for a person and awkward for a tool. A log in JSON has named fields, so a script or a log system can filter by the client address or the status without a regular expression. This part shows how to configure a JSON access log in Envoy, how to apply it and how to answer an audit question from it.

## The json_format option

The access logger takes a `log_format` setting. Inside it you give either a `text_format_source` with a text template or a `json_format`, which is a map of field names to operator strings. Envoy writes one JSON object per request, with a line break after each one. A configuration with four fields looks like this:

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

The key names are your choice. Keep them short, stable and lower case, because tools that read the log depend on them. Add the time with `%START_TIME%` so that each record carries its own time, which an audit needs.

## Applying the change

Envoy reads its bootstrap configuration when it starts. In this playground the configuration is a file from a ConfigMap, so a change to the ConfigMap does not reach the running proxy. The Deployment must be restarted so that new pods start with the new file. A rolling restart replaces the pods one by one, and the old pods stop only after the new ones are ready. If the new configuration is invalid, the new pod fails to start, and the old pod keeps serving, which you see in the rollout status.

You can validate the configuration before you restart. Envoy has a validation mode that loads a file and exits, started with the option `--mode validate`, but running it needs the Envoy binary and the file, so the rollout status is the practical check here.

## Reading the log with a tool

With one JSON object per line, `jq` can filter. The option `-R` reads raw lines and `fromjson?` parses a line and skips lines that are not JSON, such as Envoy start-up messages:

```sh
kubectl -n starfleet logs deployment/edge | jq -R 'fromjson? | select(.status == "403")'
```

Envoy writes every operator value as a string, so compare with the string `"403"`.

## Try it

Switch the log of the proxy to JSON, then find the client of the denied requests.

<!-- astrona:playground:renew -->

Edit the ConfigMap and replace the `StdoutAccessLog` entry with the one from the example above, keeping the indentation of the surrounding entries:

```sh
kubectl -n starfleet edit configmap edge-envoy
```

Restart the proxy so that it reads the file, and wait for the rollout:

```sh
kubectl -n starfleet rollout restart deployment edge
```

Then check the result:

```sh
kubectl -n starfleet rollout status deployment edge
```

If the rollout does not complete, read the log of the new pod for the configuration error:

```sh
kubectl -n starfleet logs deployment/edge --tail=20
```

When the rollout is done, wait a few seconds for new requests, then read the log:

```sh
kubectl -n starfleet logs deployment/edge --tail=20
```

Each request is one JSON object. Filter the denied ones and read the client field:

```sh
kubectl -n starfleet logs deployment/edge | jq -R 'fromjson? | select(.status == "403")'
```

The value of `client` is the IP address of the sender of the denied request. Match it with the pod list:

```sh
kubectl get pods -A -o wide
```

The address should belong to the pod `drifter` in the namespace `outpost`. You have found who asked for `/admin`, with a format that a tool can read. This closes the audit loop for HTTP: the proxy records the request, the format keeps the facts and a filter extracts the denied ones.

## Common pitfalls

> [!WARNING]
> Quote every operator in the YAML, because a value that starts with a percent sign can be misread. A restart that you forget leaves the old format in place, and the log looks unchanged. The JSON file contains client addresses and paths, which can be personal data, so apply the retention rules of your organisation. Edit only the `access_log` part: a change to the routes would alter the behaviour of the proxy, not only its logging.
