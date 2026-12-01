# The Structure Of A Collector Configuration

A collector reads one YAML file when it starts. The file has a fixed set of top-level blocks. A component that you define in a block does nothing until a pipeline uses it, and that rule is the source of many silent mistakes.

On this page, you learn what each block holds and how a pipeline joins the blocks into a data path. The configuration of Jaeger in your playground is the example throughout.

## The blocks

A collector configuration has five top-level blocks. Four of them define components, and the last one decides which components run:

- `receivers`: components that take telemetry in, such as `otlp`.
- `processors`: components that change telemetry on its way, such as `batch`.
- `exporters`: components that send telemetry out, such as a Jaeger storage exporter.
- `extensions`: components that add features to the process and are not in the data path, such as the query service and the storage of Jaeger.
- `service`: the block that turns components on. It lists the `extensions` and the `pipelines`.

Defining a component and turning it on are two separate steps. That separation lets one file hold several components while each pipeline picks only the ones it needs.

## Pipelines

A pipeline is defined under `service.pipelines`. Its name starts with the signal type, for example `traces`. It lists `receivers`, optional `processors` and `exporters`. Data flows from the receivers, through the processors in the listed order, to every exporter. A component that is defined but not listed in a pipeline is not started.

The Jaeger configuration in the playground has one pipeline:

```yaml
service:
  extensions: [jaeger_storage, jaeger_query]
  pipelines:
    traces:
      receivers: [otlp]
      exporters: [jaeger_storage_exporter]
```

The spans arrive at `otlp` and go straight to the exporter that writes them to the in-memory store. There is no processor. The two extensions run beside the pipeline: `jaeger_storage` holds the store, and `jaeger_query` serves the API and the web interface on port 16686.

Now check that this pipeline works. List the services that Jaeger knows:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/v3/services
```

The answer lists service names such as `edge`. Every name there came in through the `otlp` receiver and the `traces` pipeline. The Jaeger tab in the browser shows the same names in its service list.

The configuration is the full description of the data path. What it does not have yet is any step between the receiver and the exporter.

## Common pitfalls

> [!WARNING]
> A processor that you define but forget in `service.pipelines` has no effect, and the collector does not warn you. A component name in a pipeline that has no definition stops the collector at start. After a change to the configuration, the collector must restart.
