---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Add A Batch Processor To The Jaeger Pipeline

Solve this question on: `terminal`

Jaeger in `monitoring` is built on the OpenTelemetry Collector and reads the ConfigMap `jaeger-config`. Its `traces` pipeline has no processor, so every span is sent to the store alone. The platform team asks for a `batch` processor.

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-03-01)"
```

Change the ConfigMap `jaeger-config` in the namespace `monitoring`:

1. Define a `batch` processor with `send_batch_size: 512` and `timeout: 5s`.
2. Add `batch` to the `processors` list of the `traces` pipeline.
3. Restart the Deployment `jaeger` and wait until it is ready.

Keep every other block of the configuration. After the restart, Jaeger must still list the service `edge`.
