---
estimated_duration: 30m
---

# Lab: Add A Batch Processor To The Jaeger Pipeline

Graded lab. **UNTESTED**: the files passed static checks only (`astrona validate`, `bash -n`). The lab has not been run, and the reference solution has not been proven.

The task is in `question.md`; the walkthrough is in `solution.md`.

## Run it

```sh
astrona run -c sections/section-020/module-03/labs/lab-01
astrona submit -c sections/section-020/module-03/labs/lab-01
astrona destroy ats-087-lab-020-03-01
```

## Checks

| Script | What it proves |
| --- | --- |
| `validate-batch-processor-defined.sh` | The Jaeger configuration defines a batch processor with a batch size of 512 |
| `validate-batch-in-traces-pipeline.sh` | The traces pipeline lists the batch processor |
| `validate-jaeger-restarted-and-serving.sh` | Jaeger runs again with the new configuration and lists the service edge |
