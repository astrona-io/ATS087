# Find Dropped Flows With Hubble — Solution

You solve this lab with Hubble, one ConfigMap and one Helm upgrade. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Check the Cilium agents, the Hubble parts and the workloads:

```sh
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
kubectl -n kube-system get deployment hubble-relay hubble-ui
kubectl -n starfleet-087-030-05-01 get pods,service,networkpolicy
kubectl -n outpost-087-030-05-01 get pods
```

There is one Cilium agent pod on each node. The `hubble` command-line tool is inside each agent pod, and each agent records only the flows of its own node. Hubble Relay collects the flows of every node, and the Hubble UI tab shows them.

## Step 2: find the dropped flows (check `dropped-source`)

A flow is Hubble's record of one packet event: who sent it, who should get it, the port, and the verdict, `FORWARDED` or `DROPPED`. Ask every agent for dropped flows that go to the `vault` namespace:

```sh
for pod in $(kubectl -n kube-system get pods -l k8s-app=cilium -o name); do
  kubectl -n kube-system exec "$pod" -c cilium-agent -- \
    hubble observe --verdict DROPPED --to-namespace starfleet-087-030-05-01 --last 20
done
```

A NetworkPolicy drop is recorded by the agent on the node of the receiving pod, so only one agent prints lines. Each line shows the source as `<namespace>/<pod>:<port>`, then the destination in the same form, then the drop reason and `DROPPED`.

You can also open the Hubble UI tab, choose the namespace `starfleet-087-030-05-01` and look in the flow list for flows to `vault` with the verdict dropped.

The source of the dropped flows is `outpost-087-030-05-01/scanner`. `courier` and `surveyor` also call `vault`, but their flows are `FORWARDED`.

## Step 3: read the port and the drop reason (check `drop-details`)

Look at the same lines again. The destination is the `vault` pod on port `9797`, the metrics port. The `vault-ingress` policy allows only TCP port 9898, so the drop reason is `Policy denied`.

If you prefer exact field names, ask for JSON. The drop reason is in `flow.drop_reason_desc` as `POLICY_DENIED`, and the port is in `flow.l4.TCP.destination_port`:

```sh
kubectl -n kube-system exec ds/cilium -c cilium-agent -- \
  hubble observe --verdict DROPPED --to-namespace starfleet-087-030-05-01 --last 1 -o json
```

`ds/cilium` picks one agent pod. If it prints nothing, that agent is on the other node; use the loop from Step 2 instead.

Record the findings. Save this as `configmap-flow-audit.yaml`:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: flow-audit
  namespace: starfleet-087-030-05-01
data:
  source-pod: outpost-087-030-05-01/scanner
  destination-port: "9797"
  drop-reason: Policy denied
```

Apply it:

```sh
kubectl apply -f configmap-flow-audit.yaml
```

Quote the port. A ConfigMap value must be a string, and an unquoted `9797` is a number.

## Step 4: enable Hubble metrics (check `drop-metrics`)

Hubble metrics are off by default. The Helm value `hubble.metrics.enabled` lists the metrics to turn on. `--reuse-values` keeps every value of the first install and changes only this one:

```sh
helm upgrade cilium cilium --repo https://helm.cilium.io --version 1.21.0-pre.4 \
  --namespace kube-system \
  --reuse-values \
  --set hubble.metrics.enabled="{drop,flow}" \
  --wait --timeout 10m
```

The upgrade writes the new list into the ConfigMap `cilium-config` and creates the Service `hubble-metrics`. The running agents read their configuration only when they start, so restart them:

```sh
kubectl -n kube-system rollout restart daemonset/cilium
kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
```

## Step 5: test the metrics (checks `drop-metrics`)

Each agent serves Hubble metrics on port 9965. Read them through the API server:

```sh
for pod in $(kubectl -n kube-system get pods -l k8s-app=cilium -o name); do
  kubectl get --raw "/api/v1/namespaces/kube-system/pods/${pod#pod/}:9965/proxy/metrics" | grep -E '^hubble_(drop|flows_processed)_total'
done
```

`hubble_flows_processed_total` counts flows by protocol, type and verdict. `hubble_drop_total` counts drops by reason and protocol. Within a few seconds, one agent shows `hubble_drop_total` with `reason="POLICY_DENIED"`, because `scanner` keeps calling port 9797. A Prometheus server scrapes the same endpoint through the `hubble-metrics` Service.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> Do not run `hubble observe` in one agent only and conclude that nothing is dropped. Each agent sees only its own node. Ask every agent, or use the Hubble UI, which reads from Hubble Relay.
>
> Do not run `helm upgrade` without `--reuse-values`. Without it, Helm starts again from the chart defaults and drops Hubble Relay, Hubble UI and the other install settings.
>
> Do not skip the restart. After the upgrade the ConfigMap is right, but the agents still run with the old configuration and serve no metrics on port 9965.
>
> Do not fix the drop by changing `vault-ingress`. The task asks you to report the drop, not to allow the traffic.
