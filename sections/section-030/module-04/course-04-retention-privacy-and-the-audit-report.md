---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Retention, Privacy And The Audit Report

Keeping every log forever is expensive, and keeping personal data without a reason can break the law. This part explains what an audit record holds, how long to keep it, and how to write the result down.

## What an audit record holds

An audit record answers five questions: who (the client address or identity), what (the method and the path), when (the time with the time zone), the result (the response code and flags) and where (which proxy or server wrote it). An identifier, such as the request ID or the trace ID, joins it to other records. Servers must have synchronised clocks, or the order of events across servers is wrong.

## Retention

Retention is the time a record is kept. Pick it from the rule that applies, not from the disk size. Short retention, such as 7 to 30 days, fits debugging. Audit requirements often ask for months or years, and then the store must be separate from the cluster, so that a node loss does not remove it. Old records move to cheaper storage or are deleted on schedule.

## Privacy and secrets

IP addresses and user names can be personal data. Keep only the fields the audit needs. Do not log Authorization headers, cookies or query strings that hold tokens. Remove or mask them in the collector before the store. Limit who can read the audit store, and write to it with an account that cannot delete.

## The report

A short audit report has a question, a time window, the source of the data, the result and the limits. For example: "In the last 2000 lines of the log of `edge`, 120 requests got the code 403, all for the path `/admin`." The limits sentence says that the window is the last 2000 lines and that the client address is not in the default format.

## Try it

<!-- astrona:playground:renew -->

Write the counts for your own report. Count the denied requests and the distinct paths among them:

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | grep '" 403 ' | awk -F'"' '{print $2}' | sort | uniq -c
```

Each row is a quoted request, for example the method and the path, with its count. Add the window to your note: the number of lines you read.

You now have the full path from a log line to a written, bounded audit statement.

## Common pitfalls

> [!WARNING]
> A report without its time window and its source cannot be checked. Do not state a count as "all requests" when it comes from the last lines of one pod. Also do not copy full log lines with tokens or personal data into a ticket.
