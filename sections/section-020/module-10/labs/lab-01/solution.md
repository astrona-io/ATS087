---
draft: true
exam_objectives:
- Troubleshooting End to End Network Performance with Tracing
---
# Find A Trace By Its Trace ID: Solution

Connect to the cluster first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-lab-020-01-01)"
```

## Step 1: Send the request with a trace context

The W3C `traceparent` header has four fields separated by dashes: the version `00`, the 32-character trace ID, the 16-character parent span ID and the flags. The flags value `01` marks the trace as sampled. The `edge` proxy reads the header, keeps the trace ID and starts its own span as a child of the parent span ID.

```sh
kubectl -n starfleet exec shuttle -- curl -s -o /dev/null -w '%{http_code}\n' \
  -H 'traceparent: 00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01' \
  http://edge.starfleet.svc.cluster.local:8080/delay/1
```

## Step 2: Read the trace from Jaeger

Envoy sends spans in batches, so wait a few seconds. Then fetch the trace by its ID.

```sh
kubectl -n starfleet exec shuttle -- curl -s http://jaeger.monitoring.svc.cluster.local:16686/api/traces/4bf92f3577b34da6a3ce929d0e0e4736 > trace.json
```

Run the three jq filters on your machine. Each span has a `processID`, and the `processes` object maps the ID to a service name.

```sh
jq -r '[.data[0].processes[].serviceName] | unique | join(",")' trace.json
jq -r '.data[0].spans | length' trace.json
jq -r '.data[0] as $trace | $trace.spans | max_by(.duration) | $trace.processes[.processID].serviceName' trace.json
```

## Step 3: Save the report

Use the values that the three filters printed. Replace the three placeholders and save this as `trace-report.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: trace-report
  namespace: starfleet
data:
  services: <SERVICES>
  span-count: "<COUNT>"
  longest-service: <LONGEST>
```

Apply it:

```sh
kubectl apply -f trace-report.yaml
```

Submit with `astrona submit -c sections/section-020/module-10/labs/lab-01`. When you finish, remove the environment with `astrona destroy ats-087-lab-020-01-01`.

## Common pitfalls

> [!WARNING]
> A trace ID has exactly 32 hexadecimal characters and a parent span ID has 16. A header with another length is ignored and Envoy starts a new trace with a random ID. Quote the number in the ConfigMap (`"2"`), because a ConfigMap value must be a string.
