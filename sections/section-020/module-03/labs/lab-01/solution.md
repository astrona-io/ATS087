---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Add A Batch Processor To The Jaeger Pipeline: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-03-01)"
```

## Step 1: Read the configuration

```sh
kubectl -n monitoring get configmap jaeger-config -o jsonpath='{.data.config\.yaml}'
```

## Step 2: Add the processor and use it in the pipeline

Save this as `jaeger-config.yaml`. It repeats the original blocks and adds the processor:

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
kubectl apply -f jaeger-config.yaml
```

## Step 3: Restart Jaeger

```sh
kubectl -n monitoring rollout restart deployment/jaeger
kubectl -n monitoring rollout status deployment/jaeger
```

After a minute, check that traces arrive again:

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/services
```

Submit with `astrona submit -c sections/section-020/module-03/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-020-03-01`.

## Common pitfalls

> [!WARNING]
> Defining the processor is not enough: it must also be listed under `processors` in the `traces` pipeline, and Jaeger must restart. The restart empties the in-memory store, so wait a minute for new traces before you submit.
