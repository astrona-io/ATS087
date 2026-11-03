---
estimated_duration: 30m
---

# Lab: Find The Busiest Pod From Network Metrics

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-010/module-01/labs/lab-01
astrona submit -c sections/section-010/module-01/labs/lab-01
astrona destroy ats-087-lab-010-01-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-busiest-receiver-recorded.sh` | The report names the pod that receives the most traffic |
| `validate-drop-metric-recorded.sh` | The report names the node metric for dropped received packets |
| `validate-receive-query-works.sh` | The saved query returns per-pod receive rates from Prometheus |
