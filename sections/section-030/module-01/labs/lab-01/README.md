---
estimated_duration: 30m
---

# Lab: Enable And Read CoreDNS Query Logs

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-030/module-01/labs/lab-01
astrona submit -c sections/section-030/module-01/labs/lab-01
astrona destroy ats-087-lab-030-01-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-log-plugin-enabled.sh` | The Corefile of CoreDNS contains the log plugin |
| `validate-nxdomain-name-recorded.sh` | The report holds a name that CoreDNS answered with NXDOMAIN in its logs |
| `validate-client-ip-recorded.sh` | The report holds the pod IP address of the client that sent the NXDOMAIN queries |
