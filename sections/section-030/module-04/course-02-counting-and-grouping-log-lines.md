---
draft: true
exam_objectives:
- Auditing Traffic with Logs
---
# Counting And Grouping Log Lines

An audit question is almost always a count or a group: how many denied requests, from which client, for which path. This part shows the shell tools for the job, for text logs and for JSON logs.

## Text logs

`grep` selects lines. `grep -c` counts them. For a field, `awk` splits each line. With the quote character as the separator, the third field of an Envoy default line starts with the response code:

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | awk -F'"' '{print $3}' | awk '{print $1}' | sort | uniq -c
```

The first `awk` keeps the text after the quoted request. The second keeps its first word, the response code. `sort | uniq -c` counts equal lines, one count for each response code.

## JSON logs

When the access log is JSON, one object per line, `jq` reads fields by name. A group count by status looks like this:

```sh
jq -s 'group_by(.response_code) | map({code: .[0].response_code, count: length})'
```

The option `-s` reads all lines into one array. `group_by` sorts and groups the objects by a field, and `map` builds one result for each group. A JSON log needs no splitting rules, so it is the better format for an audit.

## Time windows

To count only recent lines, use `kubectl logs --since=10m`. For a store with a query language, the same question uses a time range in the query.

## Try it

<!-- astrona:playground:renew -->

Count the lines of `edge` for each response code:

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | awk -F'"' '{print $3}' | awk '{print $1}' | sort | uniq -c
```

The output has one row for each code, with the count first. In the playground there is at least the code 403 from `drifter`. Then count only the lines of the last minute:

```sh
kubectl -n starfleet logs deployment/edge --since=1m | grep -c '" 403 '
```

You can now answer how many. The next part answers which request.

## Common pitfalls

> [!WARNING]
> `--tail` limits the number of lines, so a count with `--tail=2000` is a count of the last 2000 lines, not of all requests. State the window in your report. Counting with `grep 403` also matches byte counts and IDs that contain 403, so match the quoted pattern `" 403 `.
