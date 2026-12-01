# Retention, Privacy And The Audit Report

Keeping every log forever is expensive, and keeping personal data without a reason can break the law. An audit also ends with a written answer, and an answer that does not say where it came from cannot be checked.

On this page, you learn what an audit record holds, how to choose how long to keep it, which data to leave out, and how to write a short report.

## What an audit record holds

An audit record answers five questions:

- **Who:** the client address or identity.
- **What:** the method and the path.
- **When:** the time, with the time zone.
- **Result:** the response code and flags.
- **Where:** the proxy or server that wrote the record.

An identifier, such as the request ID or the trace ID, joins the record to other records. The clocks of all servers must be synchronised, or the order of events across servers is wrong.

## Retention

Retention is how long a record is kept. Choose it from the rule that applies to your organisation, not from the size of the disk. A short retention, such as 7 to 30 days, fits debugging. Audit requirements often ask for months or years. Then the store must be separate from the cluster, so that the loss of a node does not remove it. Old records move to cheaper storage or are deleted on a schedule.

## Privacy and secrets

IP addresses and user names can be personal data. Keep only the fields the audit needs. Never log `Authorization` headers, cookies or query strings that hold tokens. Remove or mask them in the collector, before they reach the store. Limit who can read the audit store, and write to it with an account that cannot delete records.

## The report

A short audit report has five parts: the question, the time window, the source of the data, the result, and the limits. For example: "In the last 2000 lines of the log of `edge`, 120 requests got the code 403, all for the path `/admin`." The limits sentence then says that the window is the last 2000 lines of one pod, and that the default format has no client address.

## Counting for your own report

Count the denied requests in your playground and group them by request:

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | grep '" 403 ' | awk -F'"' '{print $2}' | sort | uniq -c
```

Each row is one quoted request, the method, the path and the protocol, with its count in front. Write the window next to the number: the count of lines you read.

You can now go from a log line to a written audit statement that says what it covers and what it does not.

## Common pitfalls

> [!WARNING]
> A report without its time window and its source cannot be checked. Do not call a count "all requests" when it comes from the last lines of one pod. Do not paste full log lines with tokens or personal data into a ticket.
