---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# The Fields Of An Access Log Line

Before you count anything, you must know what each part of a line means. The default access log format of Envoy is a fixed text line. This part names its fields, so that a command can pick the right one.

## The default format

The default format of the stdout access logger is:

```text
[%START_TIME%] "%REQ(:METHOD)% %REQ(X-ENVOY-ORIGINAL-PATH?:PATH)% %PROTOCOL%" %RESPONSE_CODE% %RESPONSE_FLAGS% %BYTES_RECEIVED% %BYTES_SENT% %DURATION% %RESP(X-ENVOY-UPSTREAM-SERVICE-TIME)% "%REQ(X-FORWARDED-FOR)%" "%REQ(USER-AGENT)%" "%REQ(X-REQUEST-ID)%" "%REQ(:AUTHORITY)%" "%UPSTREAM_HOST%"
```

In words: the start time, the quoted method, path and protocol, the response code, the response flags, the bytes received, the bytes sent, the duration in milliseconds, the upstream service time, then four quoted request headers and the upstream host.

## What is missing

The default format has no field for the address of the client. The header `X-Forwarded-For` holds it only when a proxy in front adds it. To record the client address, the format must add `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%`. An audit that must name the client needs that change before the event, not after.

## The response flags

`%RESPONSE_FLAGS%` shows why Envoy ended a request in a special way. The value `-` means nothing special. Short codes such as `UF` (upstream connection failure), `UH` (no healthy upstream) and `NR` (no route) name the cause.

## Try it

<!-- astrona:playground:renew -->

Read three lines of the log of the proxy:

```sh
kubectl -n starfleet logs deployment/edge --tail=3
```

Match each part of a line with the fields above: find the quoted method and path, the response code after it, and the quoted `User-Agent`. Lines from `drifter` have the path `/admin` and the code 403.

You can now read a line field by field. The next part counts them.

## Common pitfalls

> [!WARNING]
> A text log with fields split by spaces breaks when a field contains spaces, such as a user agent. That is why the quoted fields exist. When you split a line with `awk`, split by the quote character first.
