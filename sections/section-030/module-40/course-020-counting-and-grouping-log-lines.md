# Counting And Grouping Log Lines

An audit question is almost always a count or a group: how many requests were denied, from which client, for which path. You rarely need a log system for that. The shell tools on your machine can answer it from the output of `kubectl logs`.

On this page, you count the lines of a text log by response code, see how the same question looks for a JSON log, and limit a count to a time window.

## Text logs

`grep` selects lines, and `grep -c` counts them. To read one field of a line, `awk` splits the line into parts. With the quote character as the separator, the third part of a default Envoy line is the text after the quoted request, and its first word is the response code:

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | awk -F'"' '{print $3}' | awk '{print $1}' | sort | uniq -c
```

The first `awk` keeps the text after the quoted request. The second `awk` keeps the first word of that text, the response code. `sort | uniq -c` puts equal codes next to each other and counts them, so you get one row for each response code with its count in front.

## JSON logs

When the access log is JSON, with one object per line, `jq` reads each field by its name. This filter groups the records by status and counts each group:

```sh
jq -s 'group_by(.response_code) | map({code: .[0].response_code, count: length})'
```

The option `-s` reads all lines into one array. `group_by` sorts the objects and puts the ones with the same field value in one group. `map` then builds one result for each group, with the code and the number of records. A JSON log needs no splitting rules, which is why it is the better format for an audit.

## Time windows

A count is only meaningful for a stated window. To count only recent lines, use `kubectl logs --since=10m` instead of `--tail`. A log store with a query language asks the same question with a time range in the query.

## Counting in your playground

Count the lines of `edge` for each response code:

```sh
kubectl -n starfleet logs deployment/edge --tail=2000 | awk -F'"' '{print $3}' | awk '{print $1}' | sort | uniq -c
```

The output has one row for each code, with the count first. In the playground, there is at least the code 403 from `drifter`. Then count only the denied lines of the last minute:

```sh
kubectl -n starfleet logs deployment/edge --since=1m | grep -c '" 403 '
```

You can now say how many requests got each answer in a window you chose. What a count cannot tell you is which single request a user complains about. For that, you need an identifier.

## Common pitfalls

> [!WARNING]
> `--tail` limits the number of lines, so a count with `--tail=2000` counts the last 2000 lines, not all requests. State the window in your report. `grep 403` also matches byte counts and IDs that contain 403, so match the quoted pattern `" 403 ` instead.
