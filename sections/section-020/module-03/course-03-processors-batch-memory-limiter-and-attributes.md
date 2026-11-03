---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Processors: Batch, Memory Limiter And Attributes

Between the receiver and the exporter, processors change or hold the data. The order in the list is the order of execution, so a wrong order gives wrong results. This part explains three processors that most pipelines use.

## batch

The `batch` processor groups spans and sends them in larger sets. Sending one request for each span costs much more network and CPU than sending one request for 100 spans. The main fields are `send_batch_size`, the number of spans that triggers a send, and `timeout`, the longest time a span waits before the batch is sent anyway.

```yaml
processors:
  batch:
    send_batch_size: 512
    timeout: 5s
```

## memory_limiter

The `memory_limiter` processor protects the collector from running out of memory. When the memory use passes the limit, it refuses new data, and the senders must retry. It must be the first processor in the pipeline, so that data is refused before it uses more memory.

## attributes and resource

The `attributes` processor adds, changes or removes span attributes, for example to delete an attribute that holds a secret. The `resource` processor does the same for the resource attributes, such as adding `deployment.environment`.

## The order

A usual order is `memory_limiter`, then processors that change data, then `batch` last. The batch must be last because it holds data, and every processor after it would work on delayed data.

## Try it

<!-- astrona:playground:renew -->

Save the change below as `jaeger-config-batch.yaml` after you read the whole file. It adds a `batch` processor to the ConfigMap of Jaeger. The file replaces the whole ConfigMap, so it repeats the original blocks:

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

Then restart Jaeger so that it reads the file, and wait for it:

```sh
kubectl -n monitoring rollout restart deployment/jaeger
kubectl -n monitoring rollout status deployment/jaeger
```

The in-memory store starts empty after the restart. New traces appear after a few seconds, because `caller` keeps sending requests, and with the batch processor they can appear up to 5 seconds later.

You now know how a pipeline changes the data. The last question in this module is which spans to keep when there are too many.

## Common pitfalls

> [!WARNING]
> A change of the ConfigMap does not reload a collector that has already started. Restart the Deployment. The in-memory store loses all traces at a restart, so do not restart a collector while you are still reading a trace in it.
