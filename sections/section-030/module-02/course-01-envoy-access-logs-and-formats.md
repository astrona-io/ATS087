---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Envoy Access Logs And Formats

An access log is a record of every request that a proxy handled. It is the main source for questions such as who called a path or how many requests were denied. This part explains how Envoy writes the log, what the default format holds and which fields you can add.

## Access loggers

An Envoy listener accepts connections, and the HTTP connection manager inside it handles the requests. The connection manager has a list `access_log`, and each entry is an access logger with a name and a typed configuration. The logger `envoy.access_loggers.stdout` writes to the standard output of the Envoy process, so the lines appear in `kubectl logs`. Other loggers write to a file or send the lines over gRPC to a log service.

In this playground the entry has only the type `StdoutAccessLog` and no format. Envoy then uses its default format.

## The default format

The default text format is a single line with these parts, in this order: the start time, the method, the path, the protocol, the response code, the response flags, the bytes received, the bytes sent, the duration, the upstream service time, the forwarded-for header, the user agent, the request ID, the authority and the upstream host.

The default format does not print the address of the client. It prints the `X-Forwarded-For` header, which a proxy or load balancer in front of Envoy sets. A client that connects directly does not send that header, so the field is a dash. For an audit this is a gap, because the denied request cannot be tied to a source.

## Format operators

You build your own format from command operators, which are words that start and end with a percent sign. The operators for this module are:

- `%START_TIME%`: when the request started.
- `%REQ(:METHOD)%` and `%REQ(:PATH)%`: the HTTP method and the path. The syntax `%REQ(name)%` reads a request header, and the names that begin with a colon are the HTTP pseudo headers.
- `%RESPONSE_CODE%`: the HTTP status code of the answer.
- `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%`: the IP address of the connected client, without its port. In Envoy, downstream means the side that sends the request to the proxy.
- `%RESPONSE_FLAGS%`: short codes that tell why a request failed, such as `NR` for no route or `UF` for an upstream connection failure.
- `%DURATION%`: the total time of the request in milliseconds.

The address `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` is the peer of the TCP connection. If a load balancer sits in front of Envoy, it shows the address of the load balancer, not of the user, and the forwarded-for header is then the better source.

```mermaid
flowchart LR
  D["drifter: /admin"] --> E["edge Envoy"]
  F["fetcher: /"] --> E
  E -->|"allowed"| P["probe"]
  E -->|"403 direct response"| D
  E --> L["access log on standard output"]
```

The diagram shows two clients, one request that is forwarded and one that the proxy answers itself with a 403, and the log that records both.

The response flags are worth learning, because they explain failures that the status code alone hides. A flag of `-` means that nothing went wrong. A request that returns 503 with the flag `UF` failed because Envoy could not connect to the upstream host, and a 503 with `UH` means that no healthy upstream host was available. The same status can therefore have different causes, and the flags tell which one applies.

An access log line is written when the request ends, not when it starts. A request that is still running does not appear yet, and a long request shows its full duration only at the end. The start time in the line is the time at which the request began.

## A direct response

The route of this playground has a rule for the prefix `/admin` with a `direct_response`. Envoy answers such a request itself, with the status 403 and the body `forbidden`, and never contacts the web server. The request still appears in the access log, so the log is the only place where the denied traffic is visible.

## Try it

Read the current log and see what the default format shows.

<!-- astrona:playground:renew -->

Show the configuration of the proxy:

```sh
kubectl -n starfleet get configmap edge-envoy -o yaml
```

Find the `access_log` entry and note that it has no format. Read the last lines of the proxy log:

```sh
kubectl -n starfleet logs deployment/edge --tail=10
```

Each line has a time, a method and a path, a status code and more fields. Find the denied lines:

```sh
kubectl -n starfleet logs deployment/edge --tail=100 | grep ' 403 '
```

You should see the path `/admin` with 403. Look at the field where the client should be. It is a dash, because no forwarded-for header was sent. Compare with the allowed requests for `/`, which have the status 200. The log shows that something asks for `/admin`, but not who does. List the pod addresses to see which clients exist:

```sh
kubectl get pods -A -o wide
```

You cannot tell from the default log which of them sent the denied request. The next part fixes this with a format of your own.

The next part moves from this text format to a structured one. Before that, note that the lines you read now are the evidence that the structured format has to keep: the time, the method, the path and the status.

## Common pitfalls

> [!WARNING]
> The `X-Forwarded-For` field in the default format is set by the client or by a proxy in front of Envoy, so it is not proof of the origin. Do not treat a dash as a missing request: it only means that no header was sent. The downstream remote address is the TCP peer, which can be a load balancer instead of the real client.
