# Add A Batch Processor To The Jaeger Pipeline — Solution

Keep `astrona submit --watch` running in a second terminal while you work. It grades the lab again after each change and shows which checks pass, without ending the attempt. Run the commands below in your first terminal.

## Step 1: look at the starting state

Print the configuration that Jaeger reads.

```sh
kubectl -n monitoring-087-020-03-01 get configmap jaeger-config -o jsonpath='{.data.config\.yaml}'
```

Jaeger version 2 is an OpenTelemetry Collector build. A collector configuration lists components (receivers, processors, exporters and extensions) and then joins them into pipelines under `service.pipelines`. Here the `traces` pipeline takes spans from the receiver `otlp` and hands them straight to the exporter `jaeger_storage_exporter`. There is no `processors` block. The Jaeger UI tab already lists the service `edge`, because the proxies send spans all the time.

## Step 2: define the batch processor (check `batch-processor-defined`)

A processor works on spans between the receiver and the exporter. The processor `batch` collects spans and sends them on as a group: when it holds 512 spans (`send_batch_size`) or when 5 seconds (`timeout`) have passed, whichever comes first. The steps below write the whole ConfigMap with the new block and the pipeline change at once.

Save this as `configmap-jaeger-config.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: jaeger-config
  namespace: monitoring-087-020-03-01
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
kubectl apply -f configmap-jaeger-config.yaml
```

The new top-level block `processors` defines `batch`. Defining a component does not run it: the collector uses only the components that a pipeline names.

## Step 3: add batch to the traces pipeline (check `batch-in-traces-pipeline`)

The same file already adds the line `processors: [batch]` under `service.pipelines.traces`, between `receivers` and `exporters`. Check that the stored configuration has it:

```sh
kubectl -n monitoring-087-020-03-01 get configmap jaeger-config -o jsonpath='{.data.config\.yaml}' | grep -n 'processors'
```

The command prints two lines: the `processors:` block at the top level and the `processors: [batch]` line in the pipeline.

## Step 4: restart Jaeger (check `jaeger-restarted-and-serving`)

Jaeger reads its configuration file only when it starts, so the running pod still uses the old pipeline. Restart the Deployment and wait for the new pod:

```sh
kubectl -n monitoring-087-020-03-01 rollout restart deployment/jaeger
kubectl -n monitoring-087-020-03-01 rollout status deployment/jaeger --timeout=240s
```

Jaeger keeps spans in memory, so the restart empties the store. The proxies keep sending spans, and the processor `batch` passes them to the store at least every 5 seconds.

## Step 5: test it

Ask the query API for the services it knows:

```sh
kubectl -n starfleet-087-020-03-01 exec shuttle -- curl -s http://jaeger.monitoring-087-020-03-01.svc.cluster.local:16686/api/v3/services; echo
```

After a few seconds the list has `edge` and `backend` again. In the Jaeger UI tab, reload the page: the service list shows the same names. If the pod does not become ready, read its log with `kubectl -n monitoring-087-020-03-01 logs deployment/jaeger`; a typo in the configuration stops the collector at startup.

## Step 6: submit

When every check passes, stop the watch and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> A processor that is defined but not listed in the pipeline does nothing, and a processor listed in the pipeline but not defined stops Jaeger from starting. A change to the ConfigMap does not reach the running pod: restart the Deployment after the last change, or the restart check fails. Wrong indentation moves `processors` inside another block, so keep it at the same level as `receivers` and `exporters`.
