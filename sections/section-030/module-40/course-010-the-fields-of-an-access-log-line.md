# The Fields Of An Access Log Line

Before you count anything in a log, you must know what each part of a line means. A count of the wrong field gives a wrong answer that looks right. The default access log of Envoy is a fixed text line, so each field always sits in the same place.

On this page, you name the fields of the default Envoy line, see which field an audit misses, and match the fields against real lines from your playground.

## The default format

The default format of the Envoy stdout access logger is:

```text
[%START_TIME%] "%REQ(:METHOD)% %REQ(X-ENVOY-ORIGINAL-PATH?:PATH)% %PROTOCOL%" %RESPONSE_CODE% %RESPONSE_FLAGS% %BYTES_RECEIVED% %BYTES_SENT% %DURATION% %RESP(X-ENVOY-UPSTREAM-SERVICE-TIME)% "%REQ(X-FORWARDED-FOR)%" "%REQ(USER-AGENT)%" "%REQ(X-REQUEST-ID)%" "%REQ(:AUTHORITY)%" "%UPSTREAM_HOST%"
```

Read from left to right, a line holds:

1. the start time, in square brackets;
2. the method, the path and the protocol, in one pair of quotes;
3. the response code and the response flags;
4. the bytes received and the bytes sent;
5. the duration in milliseconds and the upstream service time;
6. four request headers, each in quotes: `X-Forwarded-For`, `User-Agent`, `X-Request-Id` and the authority;
7. the upstream host, in quotes.

## What is missing

The default format has no field for the address of the client. The `X-Forwarded-For` header holds an address only when a proxy in front of Envoy adds one. To record the client address, the format must add `%DOWNSTREAM_REMOTE_ADDRESS_WITHOUT_PORT%`. An audit that must name the client needs that change before the event happens, because a line that was written without the field cannot get it later.

## The response flags

`%RESPONSE_FLAGS%` shows why Envoy ended a request in a special way. The value `-` means nothing special happened. Short codes name the cause: `UF` for an upstream connection failure, `UH` for no healthy upstream host, and `NR` for no route.

## Matching a real line

Read three lines of the proxy log in your playground:

```sh
kubectl -n starfleet logs deployment/edge --tail=3
```

Match each part of a line with the list above. Find the quoted method and path, the response code right after the closing quote, and the quoted `User-Agent`. Lines from `drifter` have the path `/admin` and the code 403.

You can now read a line field by field and know which fact each field holds. The next question is how to turn many such lines into a count.

## Common pitfalls

> [!WARNING]
> A text log whose fields are split by spaces breaks when a field contains spaces, such as a user agent. That is why some fields are in quotes. When you split a line with `awk`, split by the quote character first, not by spaces.
