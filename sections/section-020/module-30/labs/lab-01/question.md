# Add A Batch Processor To The Jaeger Pipeline

Jaeger in `monitoring-087-020-03-01` is built on the OpenTelemetry Collector and reads its configuration from the ConfigMap `jaeger-config`, whose `traces` pipeline has no processor. The platform team asks you to batch spans before Jaeger stores them.

1. In `jaeger-config`, define a processor `batch` with `send_batch_size: 512` and `timeout: 5s`.
2. Add `batch` to the `processors` list of the `traces` pipeline.
3. Restart the Deployment `jaeger` so it runs the new configuration; Jaeger must still list the service `edge`.

Constraints: keep every other block of the configuration, and change nothing in `starfleet-087-020-03-01`.
