---
estimated_duration: 30m
---

# Lab: Find The Slowest Request In Jaeger

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-020/module-20/labs/lab-01
astrona submit -c sections/section-020/module-20/labs/lab-01
astrona destroy ats-087-lab-020-02-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-slow-trace-is-slow.sh` | The reported trace ID belongs to a trace with a span longer than 2.9 seconds |
| `validate-slow-path-recorded.sh` | The report holds the request path of the slow trace |
| `validate-slowest-service-recorded.sh` | The report names the service with the longest span in the slow trace |
