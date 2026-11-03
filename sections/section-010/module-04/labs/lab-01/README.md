---
estimated_duration: 30m
---

# Lab: Add A Severity Label And A Duration To A Latency Alert

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-010/module-04/labs/lab-01
astrona submit -c sections/section-010/module-04/labs/lab-01
astrona destroy ats-087-lab-010-04-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-alert-rule-loaded.sh` | Prometheus has loaded the alert rule DnsSlowAnswers and the rule is healthy |
| `validate-alert-has-severity-and-duration.sh` | The alert has the label severity page and waits 120 seconds |
| `validate-alert-uses-quantile-of-dns-duration.sh` | The expression uses histogram_quantile on the CoreDNS duration buckets |
