---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# The Structure Of A Collector Configuration

A collector reads one YAML file at start. The file has a fixed set of top-level blocks, and a component that is defined in a block does nothing until a pipeline uses it. This part explains each block, using the configuration of Jaeger in the playground as the example.

## The blocks

- `receivers`: components that take telemetry in, such as `otlp`.
- `processors`: components that change telemetry on its way, such as `batch`.
- `exporters`: components that send telemetry out, such as a Jaeger storage exporter.
- `extensions`: components that add features to the process and are not in the data path, such as the query service and the storage of Jaeger.
- `service`: the block that turns components on. It lists the `extensions` and the `pipelines`.

## Pipelines

A pipeline is defined under `service.pipelines` and has a name that starts with the signal type, for example `traces`. It lists `receivers`, optional `processors` and `exporters`. Data flows from the receivers through the processors in the listed order to every exporter. A component that is defined but not listed in a pipeline is not started.

The Jaeger configuration in the playground has one pipeline:

```yaml
service:
  extensions: [jaeger_storage, jaeger_query]
  pipelines:
    traces:
      receivers: [otlp]
      exporters: [jaeger_storage_exporter]
```

The spans arrive at `otlp` and go straight to the exporter that writes them to the in-memory store. There is no processor.

## Try it

<!-- astrona:playground:renew -->

Check that the pipeline works by listing the services that Jaeger knows:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/services
```

The answer lists service names such as `edge`. Every name there came through the `otlp` receiver and the `traces` pipeline.

The configuration is the full description of the data path. The next part adds components between the receiver and the exporter.

## Common pitfalls

> [!WARNING]
> A processor that you define but forget in `service.pipelines` has no effect, and the collector does not warn you. A component name in a pipeline that has no definition stops the collector at start. After a change to the configuration, the collector must restart.
