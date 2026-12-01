# Filtering Flows With Hubble Observe

Even a small cluster produces many flows each second: health checks, DNS lookups, the API server talking to the nodes. An audit question is narrow, such as "which pod is being blocked from `probe`, and on which port?" The `hubble observe` command answers it once you tell it which flows to keep.

On this page, you run `hubble observe`, read its default output, filter flows by namespace, pod, verdict, protocol and port, limit them in time and print them as JSON.

## Running hubble observe

The `hubble` tool is inside every Cilium agent pod, so you run it with `kubectl exec`:

```sh
kubectl -n kube-system exec ds/cilium -c cilium-agent -- hubble observe
```

`-c cilium-agent` picks the agent container of the pod. Without any option, `hubble observe` prints the last 20 flows that this agent's Hubble server holds and stops.

`ds/cilium` picks one agent pod, so you see one node. To see every node, run the same command in each agent pod:

```sh
for pod in $(kubectl -n kube-system get pods -l k8s-app=cilium -o name); do
  echo "== $pod"
  kubectl -n kube-system exec "$pod" -c cilium-agent -- hubble observe --namespace starfleet --last 20
done
```

The option `--print-node-name` adds the node name to each line, which helps when you copy lines from several agents into one report.

### Through Hubble Relay

Hubble Relay offers the flows of every node through one API, so one query covers the whole cluster. The Hubble UI uses Relay. To use Relay from the command line, you need the `hubble` tool on your own machine; the playground does not install it there. With the tool installed, forward the Relay Service to your machine and point `hubble` at it:

```sh
kubectl -n kube-system port-forward service/hubble-relay 4245:80
```

In a second terminal:

```sh
hubble observe --server localhost:4245 --namespace starfleet
```

`localhost:4245` is also the default server of the `hubble` tool, so `--server` is optional here. The filters on this page work the same way with Relay. With Relay, `--last 20` returns the last 20 flows of each node, not 20 in total.

## Reading a line

By default, `hubble observe` prints one line per flow. A line has this shape:

```text
<time>: <source> (<identity>) -> <destination> (<identity>) <type> <VERDICT> (<summary>)
```

The source and destination are `<namespace>/<pod>:<port>` for pods. The identity is the security identity number, written `(ID:<number>)`, or a reserved name such as `(world)`. The arrow is `->` for a request and `<-` for a reply; `<>` means Hubble could not tell the direction. For a dropped packet, `<type>` is the drop reason in words, such as `Policy denied`, and the verdict is `DROPPED`. The summary holds protocol details, such as `TCP Flags: SYN`.

A connection that a policy blocks shows a `SYN` packet, the first packet of a TCP connection, again and again: the client gets no answer and tries again. Cilium also reports its policy decision as a separate event, whose type starts with `policy-verdict`. So one blocked connection can produce more than one line.

## Filtering

Each filter is an option of `hubble observe`. Different filters combine with AND: a flow must match all of them. The most useful ones are:

| Option | Keeps flows that |
| --- | --- |
| `--namespace starfleet` | have a source or a destination in `starfleet` |
| `--from-namespace outpost`, `--to-namespace starfleet` | come from, or go to, that namespace |
| `--pod starfleet/probe` | have a source or a destination pod whose name starts with `probe` in `starfleet` |
| `--from-pod`, `--to-pod` | the same, for the source or the destination only |
| `--verdict DROPPED` | have that verdict, for example `FORWARDED` or `DROPPED` |
| `--drop-reason-desc POLICY_DENIED` | were dropped for that reason |
| `--protocol tcp` | use that protocol, for example `tcp`, `udp`, `icmp`, or `http` and `dns` for L7 flows |
| `--port 9898` | use that port on either side |
| `--to-port 9898`, `--from-port` | use that destination or source port |

The pod filters match a name prefix. That is useful, because a Deployment's pods have random suffixes: `--to-pod starfleet/probe` matches `probe-<suffix>`. If you leave out the namespace, the pod filters use the namespace `default`, so always write `<namespace>/<pod>`.

Some filters cannot be used together, for example `--namespace` with `--from-pod`, and `hubble` refuses such a command. Use `--from-namespace` or `--to-namespace` together with the pod filter for the other side instead.

Find the flows that the policy in your playground drops:

```sh
for pod in $(kubectl -n kube-system get pods -l k8s-app=cilium -o name); do
  kubectl -n kube-system exec "$pod" -c cilium-agent -- \
    hubble observe --verdict DROPPED --to-namespace starfleet --protocol tcp --to-port 9898
done
```

Only one agent prints lines: the agent on the node of the `probe` pod, because that is where the ingress policy is enforced. The source of each line is `outpost/drifter`. Compare that with the forwarded flows of `fetcher`:

```sh
kubectl -n kube-system exec ds/cilium -c cilium-agent -- \
  hubble observe --from-pod starfleet/fetcher --to-port 9898 --verdict FORWARDED
```

If that prints nothing, `ds/cilium` picked the agent of the other node; run it in the other agent pod.

## Limiting the time

Hubble keeps only recent flows, and you usually want fewer still:

- `--last 50` prints the last 50 matching flows. `--first 50` prints the oldest 50 that the buffer still holds.
- `--since 5m` prints flows from the last five minutes; `--until` sets an end time. Both also take a date and time.
- `--all` prints every matching flow in the buffer.
- `-f` or `--follow` keeps running and prints new flows as they arrive. Stop it with Ctrl-C.

`--follow` is the way to watch a change happen: start it, then apply or delete a policy in another terminal and see the verdict change.

## Printing JSON

The default text is for reading. For a report or a script, print JSON with `-o json`. Each line is then one JSON object with the flow under the key `flow`, plus `node_name` and `time`. The fields have the names you saw on the previous page:

```sh
kubectl -n kube-system exec ds/cilium -c cilium-agent -- \
  hubble observe --verdict DROPPED --to-namespace starfleet --last 1 -o json
```

With `jq` on your machine, pick out the audit fields. `jq` runs outside the pod, after `kubectl exec` has passed the output back:

```sh
kubectl -n kube-system exec ds/cilium -c cilium-agent -- \
  hubble observe --verdict DROPPED --to-namespace starfleet --last 20 -o json \
  | jq -r '.flow | [.time, .source.namespace + "/" + .source.pod_name, .l4.TCP.destination_port, .verdict, .drop_reason_desc] | @tsv'
```

In JSON the drop reason is the name `POLICY_DENIED`, where the text output says `Policy denied`. Both describe the same drop. Use the name in scripts, because it does not change with the output format.

Other formats exist: `-o dict` prints each flow as a block of `KEY: value` lines, and `-o table` prints aligned columns.

You can now narrow thousands of flows down to the few that answer an audit question. The next page shows the same flows in a browser and turns them into metrics.

## Common pitfalls

> [!WARNING]
> Always write the namespace in pod filters. `--pod probe` means `default/probe` and finds nothing in `starfleet`. A filter that matches nothing prints nothing, without an error, so check one filter at a time when the output is empty. `ds/cilium` picks one agent: when you look for a drop, ask every agent or use Relay. Do not search the text output for `POLICY_DENIED`; the text says `Policy denied`, and only JSON uses the name.
