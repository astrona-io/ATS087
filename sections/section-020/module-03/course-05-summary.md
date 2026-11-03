---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Summary

The OpenTelemetry Collector receives telemetry, processes it and exports it. It moves the knowledge of the back end out of the applications and applies batching, retries and sampling in one place. OTLP is the protocol that carries the data, over gRPC on port 4317 and over HTTP on port 4318.

A collector configuration has receivers, processors, exporters and extensions, and the `service` block turns them on. A pipeline lists receivers, processors in order, and exporters. A component that is not in a pipeline does not run, and a change of the file needs a restart.

The batch processor groups spans to reduce the cost of sending, and the memory limiter protects the collector and belongs first. Attribute and resource processors change the data. The batch belongs last.

Head sampling decides at the start of the trace and is cheap but blind to the result. Tail sampling decides after the whole trace has arrived, keeps the errors and the slow traces, and needs all spans of a trace in one collector instance.

- The OTLP ports are 4317 for gRPC and 4318 for HTTP.
- Order in a pipeline: memory limiter first, batch last.
- A collector must restart to read a changed configuration file.

<!-- astrona:playground:destroy -->
