# JSON Logs For An Audit

A text line is easy for a person to read and hard for a tool to parse. A log in JSON has named fields. A script or a log system can filter it by the client address or the status without a regular expression.

On this page, you configure a JSON access log in Envoy, apply it with a restart, and use it to find who sent the denied requests.

## The json_format option

The access logger takes a `log_format` setting. Inside it, you give one of two formats. A `text_format_source` is a text template. A `json_format` is a map of field names to command operators. With `json_format`, Envoy writes one JSON object per request, each on its own line.

This logger entry writes four fields:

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

You choose the key names. Keep them short, stable and in lower case, because the tools that read the log depend on them. In a real setup, also add the time with `%START_TIME%`, so that each record carries the time an audit needs.

## Applying the change

Envoy reads its bootstrap configuration once, when it starts. In this playground, the configuration is a file that comes from a ConfigMap. A change to the ConfigMap does not reach the running proxy, so you must restart the Deployment to start new pods with the new file.

A rolling restart replaces the pods one at a time. Each old pod stops only after its new pod is ready. If the new configuration is invalid, the new pod does not start, the old pod keeps serving, and the rollout does not finish.

Envoy can also check a file before you use it: started with the option `--mode validate`, it loads the configuration and exits. That needs the Envoy program and the file on your machine, so in this playground the rollout status is the practical check.

## Reading the log with a tool

With one JSON object per line, `jq` can filter the log. The option `-R` makes `jq` read raw lines. `fromjson?` parses a line as JSON and skips lines that are not JSON, such as the start-up messages of Envoy:

```sh
kubectl -n starfleet logs deployment/edge | jq -R 'fromjson? | select(.status == "403")'
```

`json_format` writes every operator value as a string, so the filter compares with the string `"403"`, not the number.

## Finding the sender of the denied requests

Now switch your playground proxy to JSON. Open the ConfigMap:

```sh
kubectl -n starfleet edit configmap edge-envoy
```

Replace the `StdoutAccessLog` entry with the entry from the example above, and keep the indentation of the entries around it. Save and close the editor. Restart the proxy so that it reads the new file:

```sh
kubectl -n starfleet rollout restart deployment edge
```

Then wait for the rollout to finish:

```sh
kubectl -n starfleet rollout status deployment edge
```

If the rollout does not finish, the log of the new pod names the configuration error:

```sh
kubectl -n starfleet logs deployment/edge --tail=20
```

When the rollout is done, wait a few seconds for new requests and run the same command again. Each request is now one JSON object. Filter the denied requests and read the `client` field:

```sh
kubectl -n starfleet logs deployment/edge | jq -R 'fromjson? | select(.status == "403")'
```

The value of `client` is the IP address of the pod that sent the request. Match it with the pod list:

```sh
kubectl get pods -A -o wide
```

The address belongs to the pod `drifter` in the `outpost` namespace. You have found who asked for `/admin`, and the format can be read by a tool. The proxy records each request, the format keeps the facts, and a filter pulls out the denied ones. What the proxy log does not show is how the lines get from the node to a place where they are kept, which is the next topic.

## Common pitfalls

> [!WARNING]
> Quote every operator in the YAML, because a value that starts with a percent sign can be misread. If you forget the restart, the old format stays and the log looks unchanged. The log holds client addresses and paths, which can be personal data, so follow the retention rules of your organisation. Change only the `access_log` part: a change to the routes changes what the proxy does, not only what it logs.
