# Summary

The OpenTelemetry Collector receives telemetry, processes it and exports it. It moves the knowledge of the backend out of the applications and applies batching, retries and sampling in one place. The OpenTelemetry Protocol (OTLP) carries the data, over gRPC on port 4317 and over HTTP on port 4318. A receiver that other pods must reach listens on `0.0.0.0`.

A collector configuration has receivers, processors, exporters and extensions, and the `service` block turns them on. A pipeline lists receivers, processors in order, and exporters, for one signal type. A component that is not in a pipeline does not run, and the collector does not warn you about it. A change to the configuration file needs a restart.

The batch processor groups spans to lower the cost of sending, and belongs last. The memory limiter protects the collector and belongs first. The attributes and resource processors change the data between them.

Head sampling decides at the start of the trace. It is cheap but blind to the result. Tail sampling decides after the whole trace has arrived, keeps the errors and the slow traces, and needs all spans of a trace in one collector instance. A collector can never keep a trace that a proxy already dropped.

Key facts to remember:

- The OTLP ports are 4317 for gRPC and 4318 for HTTP.
- Order in a pipeline: memory limiter first, batch last.
- A collector must restart to read a changed configuration file.

<!-- astrona:playground:destroy -->
