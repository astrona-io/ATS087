---
estimated_duration: 30m
---

# Lab: Find And Count The Denied Requests In The Proxy Log

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-030/module-30/labs/lab-01
astrona submit -c sections/section-030/module-30/labs/lab-01
astrona destroy ats-087-lab-030-03-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-log-directory-recorded.sh` | The report names the directory of the pod logs on the node |
| `validate-edge-pod-uid-recorded.sh` | The report holds the UID of the running edge pod |
| `validate-denied-count-recorded.sh` | The report holds a count of 403 lines that the edge log supports |
