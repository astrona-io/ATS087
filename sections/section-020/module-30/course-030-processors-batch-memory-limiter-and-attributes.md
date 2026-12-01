# Processors: Batch, Memory Limiter And Attributes

Between the receiver and the exporter, processors change the data or hold it for a while. The order in the list is the order in which they run, so a wrong order gives wrong results or a collector that runs out of memory.

On this page, you learn three kinds of processors that most pipelines use and the order they belong in. Then you add a batch processor to the Jaeger in your playground.

## The batch processor

The `batch` processor groups spans and sends them in larger sets. Sending one request for each span costs much more network and CPU than sending one request for 100 spans. Its two main fields are `send_batch_size`, the number of spans that triggers a send, and `timeout`, the longest time a span waits before the batch is sent anyway.

```yaml
processors:
  batch:
    send_batch_size: 512
    timeout: 5s
```

With these values, the processor sends as soon as 512 spans are waiting, or after 5 seconds, whichever comes first.

## The memory limiter

The `memory_limiter` processor protects the collector from running out of memory. When memory use passes the limit, it refuses new data, and the senders must retry later. It must be the first processor in the pipeline, so that data is refused before it uses more memory.

## The attributes and resource processors

The `attributes` processor adds, changes or removes span attributes. A common use is to delete an attribute that holds a secret before it reaches storage. The `resource` processor does the same for resource attributes, for example to add `deployment.environment` to every span from a cluster.

## The order

A usual order is `memory_limiter` first, then the processors that change data, then `batch` last. The batch processor belongs last because it holds data. Every processor after it would work on delayed data, and the memory limiter in front of it would no longer protect the spans that the batch is holding.

## Adding a batch processor

Now add a `batch` processor to Jaeger. The file below replaces the whole ConfigMap `jaeger-config`, so it repeats the original blocks and adds `processors` and one line in the pipeline. Read the whole file, then save it as `jaeger-config-batch.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: jaeger-config
  namespace: monitoring
data:
  config.yaml: |
    extensions:
      jaeger_storage:
        backends:
          memory-store:
            memory:
              max_traces: 100000
      jaeger_query:
        storage:
          traces: memory-store
        grpc:
          endpoint: 0.0.0.0:16685
        http:
          endpoint: 0.0.0.0:16686
    receivers:
      otlp:
        protocols:
          grpc:
            endpoint: 0.0.0.0:4317
          http:
            endpoint: 0.0.0.0:4318
    processors:
      batch:
        send_batch_size: 512
        timeout: 5s
    exporters:
      jaeger_storage_exporter:
        trace_storage: memory-store
    service:
      extensions: [jaeger_storage, jaeger_query]
      pipelines:
        traces:
          receivers: [otlp]
          processors: [batch]
          exporters: [jaeger_storage_exporter]
```

Apply it:

```sh
kubectl apply -f jaeger-config-batch.yaml
```

Jaeger read its configuration when it started, so restart it and wait for the new pod:

```sh
kubectl -n monitoring rollout restart deployment/jaeger
kubectl -n monitoring rollout status deployment/jaeger
```

The in-memory store starts empty after the restart. New traces appear after a few seconds, because `caller` keeps sending requests. With the batch processor, they can appear up to 5 seconds later than before.

You now know how a pipeline changes the data on its way. One question is still open: which spans to keep when there are too many to store.

## Common pitfalls

> [!WARNING]
> A change of the ConfigMap does not reload a collector that has already started. Restart the Deployment. The in-memory store loses all traces at a restart, so do not restart a collector while you are still reading a trace in it.
