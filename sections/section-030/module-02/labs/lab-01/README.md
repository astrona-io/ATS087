---
estimated_duration: 30m
---

# Lab: Add The Client Address To Gateway Access Logs

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-030/module-02/labs/lab-01
astrona submit -c sections/section-030/module-02/labs/lab-01
astrona destroy ats-087-lab-030-02-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-json-log-has-client.sh` | The edge proxy writes JSON access logs that contain the client address of denied requests |
| `validate-client-ip-recorded.sh` | The report holds the pod IP address of the client that is denied |
| `validate-path-and-status-recorded.sh` | The report holds the denied path and the status code |
