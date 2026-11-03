---
estimated_duration: 30m
---

# Lab: Trace One Denied Request Through The Proxy Log

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-030/module-04/labs/lab-01
astrona submit -c sections/section-030/module-04/labs/lab-01
astrona destroy ats-087-lab-030-04-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-request-line-in-log.sh` | The edge log holds a line with the identifier audit-ats087-0001 |
| `validate-response-code-matches-log.sh` | The report holds the response code that the log shows for the request |
| `validate-request-path-matches-log.sh` | The report holds the path that the log shows for the request |
