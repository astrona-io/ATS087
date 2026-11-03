---
estimated_duration: 60m
---

# Lab: Traffic Audit Capstone

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-030/capstone/labs/lab-01
astrona submit -c sections/section-030/capstone/labs/lab-01
astrona destroy ats-087-lab-030-cap
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-dns-logs-denials-only.sh` | The Corefile logs only denied DNS answers |
| `validate-dns-denial-logged.sh` | The CoreDNS logs show NXDOMAIN answers for the client that is reported |
| `validate-json-log-has-client.sh` | The edge proxy writes JSON access logs that contain the client address of denied requests |
| `validate-audit-report-clients.sh` | The report holds the DNS client and the denied HTTP client |
| `validate-audit-report-path.sh` | The report holds the denied path |
