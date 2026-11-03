---
estimated_duration: 30m
---

# Lab: Record The Saturation Signals Of A Node

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-010/module-03/labs/lab-01
astrona submit -c sections/section-010/module-03/labs/lab-01
astrona destroy ats-087-lab-010-03-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-conntrack-limit-metric-recorded.sh` | The report names the metric for the conntrack table size |
| `validate-retransmission-query-works.sh` | The saved query is a retransmission ratio that Prometheus accepts |
| `validate-targets-up-recorded.sh` | The report holds the live number of targets that are up |
