---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Summary

The default Envoy access log is a fixed text line with the start time, the quoted method, path and protocol, the response code, the response flags, the byte counts, the duration and four quoted request headers. It has no client address unless the format adds one, so an audit that needs the client must change the format first.

`grep` selects lines and `awk` picks fields, using the quote as the separator for Envoy lines. `sort | uniq -c` counts equal values. A JSON log is easier, because `jq` reads fields by name and `group_by` builds the groups. A count is only as wide as the window it was made from, so the window is part of the answer.

The `x-request-id` header joins the lines that several proxies wrote for one request, and the trace ID in a log line joins the line to its trace in Jaeger. A client can choose its own request ID, so the ID is for searching, not for proof.

An audit record holds who, what, when, the result and where, with an identifier. Retention follows the rule that applies, personal data and secrets are removed before storage, and the report states its window, its source and its limits.

- Count the response code with the quoted pattern `" 403 `.
- Use `--since` or an explicit window and state it in the report.
- The default format has no client address field.

<!-- astrona:playground:destroy -->
