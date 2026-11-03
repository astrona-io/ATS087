---
estimated_duration: 30m
---

# Lab: Alert On DNS Failures With A Prometheus Rule

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-010/module-02/labs/lab-01
astrona submit -c sections/section-010/module-02/labs/lab-01
astrona destroy ats-087-lab-010-02-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-alert-rule-loaded.sh` | Prometheus has loaded the alert rule DnsNxdomainResponses and the rule is healthy |
| `validate-alert-uses-nxdomain-metric.sh` | The rule expression uses the CoreDNS response metric filtered on NXDOMAIN |
| `validate-alert-is-active.sh` | The alert is pending or firing for the NXDOMAIN answers of the cluster |
