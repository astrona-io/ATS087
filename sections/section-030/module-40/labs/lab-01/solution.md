# Trace One Denied Request Through The Proxy Log — Solution

You solve this lab by sending one request with your own request ID, finding its line in the proxy log and writing one report ConfigMap. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read a few lines of the proxy log:

```sh
kubectl -n starfleet-087-030-04-01 logs deployment/edge --tail=5
```

Each line is in the default text format. The first quoted field is the request: method, path and protocol. The code right after it is the response code. A later quoted field holds the `x-request-id` header, which Envoy fills with a random ID when the client sends none.

## Step 2: send the request and record its ID (check `request-line-in-log`)

Send one request from `drifter` with your own ID:

```sh
kubectl -n outpost-087-030-04-01 exec drifter -- curl -s -o /dev/null -w '%{http_code}\n' \
  -H 'x-request-id: audit-ats087-0001' \
  http://edge.starfleet-087-030-04-01.svc.cluster.local:8080/admin
```

`curl` prints the code it got back. Then find the log line of that request:

```sh
kubectl -n starfleet-087-030-04-01 logs deployment/edge | grep audit-ats087-0001
```

The line holds your ID in double quotes, because the proxy kept the header the client sent.

## Step 3: read the response code from the log (check `response-code-matches-log`)

Split the line at the double quotes. The third part starts with the response code:

```sh
LINE=$(kubectl -n starfleet-087-030-04-01 logs deployment/edge | grep audit-ats087-0001 | tail -n 1)
CODE=$(printf '%s\n' "$LINE" | awk -F'"' '{print $3}' | awk '{print $1}')
echo "$CODE"
```

## Step 4: read the path from the log (check `request-path-matches-log`)

The second part is the quoted request. Its second word is the path:

```sh
REQUEST_PATH=$(printf '%s\n' "$LINE" | awk -F'"' '{print $2}' | awk '{print $2}')
echo "$REQUEST_PATH"
```

## Step 5: write the report (checks `request-line-in-log`, `response-code-matches-log` and `request-path-matches-log`)

```sh
kubectl -n starfleet-087-030-04-01 create configmap audit-record \
  --from-literal=request-id=audit-ats087-0001 \
  --from-literal=request-path="$REQUEST_PATH" \
  --from-literal=response-code="$CODE"
```

## Step 6: test the report

Put the report next to the log line:

```sh
kubectl -n starfleet-087-030-04-01 get configmap audit-record -o yaml
printf '%s\n' "$LINE"
```

The ID, the path and the code in the report must be the ones in that line.

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Do not use a variable named `PATH` for the path. It replaces the search path of your shell, and the next command is not found.
>
> Do not write the values without sending the request first. The check looks for the line with your ID in the log, and a report without it fails.
>
> Do not treat the request ID as proof of who sent the request. Any client can send any ID; it helps you search, not prove the source.
