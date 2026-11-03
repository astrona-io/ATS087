---
estimated_duration: 60m
---

# Lab: Network Health Metrics Capstone

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-010/capstone/labs/lab-01
astrona submit -c sections/section-010/capstone/labs/lab-01
astrona destroy ats-087-lab-010-cap
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-recording-rule-loaded.sh` | Prometheus has loaded the recording rule pod:network_receive_bytes:rate1m and the rule is healthy |
| `validate-recorded-series-has-fetcher.sh` | The recorded metric holds a series for the fetcher pod |
| `validate-busiest-pod-recorded.sh` | The report names the busiest receiver read from the recorded metric |
| `validate-node-drop-query-works.sh` | The saved node query returns the receive drop rate per device |
