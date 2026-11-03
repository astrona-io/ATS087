---
estimated_duration: 30m
---

# Lab: Follow A Trace Context Through Two Proxies

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-020/module-04/labs/lab-01
astrona submit -c sections/section-020/module-04/labs/lab-01
astrona destroy ats-087-lab-020-04-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-trace-exists-with-two-services.sh` | Jaeger holds the trace with at least two services |
| `validate-client-parent-recorded.sh` | The report holds the parent span ID that the client sent, and a span refers to it |
| `validate-trace-id-and-flags-recorded.sh` | The report holds the trace ID and the sampled flags that the request carried |
