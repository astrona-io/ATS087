---
estimated_duration: 30m
---

# Lab: Find A Trace By Its Trace ID

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-020/module-10/labs/lab-01
astrona submit -c sections/section-020/module-10/labs/lab-01
astrona destroy ats-087-lab-020-01-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-trace-exists.sh` | Jaeger holds a trace with the trace ID that the request carried |
| `validate-services-recorded.sh` | The report lists the services that took part in the trace |
| `validate-span-count-recorded.sh` | The report holds the live number of spans in the trace |
| `validate-longest-service-recorded.sh` | The report names the service whose span lasted longest |
