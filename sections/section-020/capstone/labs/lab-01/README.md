---
estimated_duration: 60m
---

# Lab: Restore Missing Traces At The Gateway

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-020/capstone/labs/lab-01
astrona submit -c sections/section-020/capstone/labs/lab-01
astrona destroy ats-087-lab-020-cap
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-edge-samples-requests.sh` | The edge proxy configuration samples all requests |
| `validate-edge-restarted.sh` | The edge Deployment is available with the new configuration |
| `validate-new-trace-appears.sh` | A new request without a trace header creates a trace in Jaeger |
| `validate-trace-spans-both-proxies.sh` | The new trace has spans from the edge and the backend proxy |
