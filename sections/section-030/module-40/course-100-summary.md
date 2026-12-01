# Summary

The default Envoy access log is a fixed text line. It holds the start time, the quoted method, path and protocol, the response code and flags, the byte counts, the duration, four quoted request headers and the upstream host. It has no client address unless the format adds one, so an audit that must name the client changes the format before the event.

`grep` selects lines and `awk` picks fields, with the quote character as the separator for Envoy lines. `sort | uniq -c` counts equal values. A JSON log is easier to work with, because `jq` reads fields by name and `group_by` builds the groups. A count covers only the window it was made from, so the window is part of the answer.

The `x-request-id` header joins the lines that several proxies wrote for one request. The trace ID, the second field of the `traceparent` header, joins a line to its trace in Jaeger. A client can choose its own request ID, so the ID is for searching, not for proof.

An audit record holds who, what, when, the result and where, together with an identifier. Retention follows the rule that applies, personal data and secrets are removed before storage, and a report states its window, its source and its limits.

- Match the response code with the quoted pattern `" 403 `.
- Use `--since` or another explicit window, and state it in the report.
- The default format has no client address field.

<!-- astrona:playground:destroy -->
