# Envoy Access Logs And Formats

An access log is a record of every request that a proxy handled. It is the main source for questions such as "who called this path?" or "how many requests were denied?". But the log can answer only what its format records.

On this page, you learn how Envoy writes its access log, what the default format holds and which fields you can add. Then you read the log of your playground proxy and find the gap that matters for an audit.

## Access loggers

An Envoy listener accepts connections on a port. Inside the listener, the HTTP connection manager handles the requests. The connection manager has a list called `access_log`. Each entry in that list is an access logger, with a name and a typed configuration.

The logger `envoy.access_loggers.stdout` writes to the standard output of the Envoy process, so its lines appear in `kubectl logs`. Its configuration type is `StdoutAccessLog`. Other loggers write to a file or send the lines over gRPC to a log service.

In this playground, the entry has only the type `StdoutAccessLog` and no format. Envoy then uses its default format.

## The default format

The default text format writes one line with these parts, in this order:

1. the start time
2. the method, the path and the protocol
3. the response code and the response flags
4. the bytes received and the bytes sent
5. the duration and the upstream service time
6. the `X-Forwarded-For` header
7. the user agent
8. the request ID
9. the authority (the host name the client asked for)
10. the upstream host

The default format does not print the address of the client. It prints the `X-Forwarded-For` header instead. A proxy or load balancer in front of Envoy sets that header. A client that connects to Envoy directly does not send it, so the field is a dash. For an audit, this is a gap: you cannot tie a denied request to the pod that sent it.

## Format operators

You build your own format from command operators. A command operator is a word between two percent signs, which Envoy replaces with a value for each request. These are the operators for this module:

- `%START_TIME%`: when the request started.
- `%REQ(:METHOD)%` and `%REQ(:PATH)%`: the HTTP method and the path. `%REQ(name)%` reads a request header. Names that begin with a colon are HTTP pseudo-headers.
- `%RESPONSE_CODE%`: the HTTP status code of the answer.
- `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%`: the IP address of the connected client, without its port. In Envoy, "downstream" means the side that sends the request to the proxy.
- `%RESPONSE_FLAGS%`: short codes that say why a request failed, such as `NR` for no route or `UF` for an upstream connection failure.
- `%DURATION%`: the total time of the request in milliseconds.

`%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%` is the other end of the TCP connection. If a load balancer sits in front of Envoy, this is the address of the load balancer, not of the user. In that setup, the forwarded-for header is the better source.

The response flags explain failures that the status code alone hides. A flag of `-` means that nothing went wrong. A request that returns 503 with the flag `UF` failed because Envoy could not connect to the upstream host. A 503 with `UH` means that no healthy upstream host was available. So the same status can have different causes, and the flag tells you which one applies.

Envoy writes an access log line when the request ends, not when it starts. A request that is still running does not appear yet, and a long request shows its full duration only at the end. The start time in the line is still the time at which the request began.

## A direct response

The routes of this playground proxy have a rule for the path prefix `/admin` with a `direct_response`. Envoy answers such a request itself, with the status 403 and the body `forbidden`, and never contacts the web server. The request still appears in the access log. So the log is the only place where the denied traffic is visible.

![Diagram: two requests through the edge proxy and its access log](images/envoy-access-log.svg)

The drawing shows `fetcher` being forwarded to `probe`, `drifter` getting a 403 from the proxy itself, and one access log line for each request.

## Reading the default log

Now read the log of your playground proxy and see what the default format shows. Start with the configuration of the proxy:

```sh
kubectl -n starfleet get configmap edge-envoy -o yaml
```

Find the `access_log` entry and note that it has no format. Then read the last lines of the proxy log:

```sh
kubectl -n starfleet logs deployment/edge --tail=10
```

Each line has a time, a method and a path, a status code and more fields. Find the denied requests:

```sh
kubectl -n starfleet logs deployment/edge --tail=100 | grep ' 403 '
```

You see the path `/admin` with the status 403. Look at the field where the forwarded-for address would be. It is a dash, because no client sent that header. The allowed requests for `/` have the status 200 and the same dash. To see which clients could have sent the denied request, list the pod addresses:

```sh
kubectl get pods -A -o wide
```

The default log cannot tell you which of these pods asked for `/admin`. You now know how Envoy writes its access log and which operators can fill the gap. The open question is how to write a format with those operators that a tool can also read.

## Common pitfalls

> [!WARNING]
> The `X-Forwarded-For` header is set by the client or by a proxy in front of Envoy, so it is not proof of where a request came from. A dash in that field does not mean the request is missing: it only means that no header was sent. The downstream remote address is the other end of the TCP connection, which can be a load balancer instead of the real client.
