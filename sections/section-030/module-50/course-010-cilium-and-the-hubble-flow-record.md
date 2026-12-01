# Cilium And The Hubble Flow Record

When a pod cannot reach a Service, the first question of an audit is simple: did the packets leave the pod, and did the network plugin let them through? A network plugin that blocks traffic for a NetworkPolicy is the only part of the cluster that knows the answer. Cilium writes that answer down as a flow.

On this page, you learn what a flow is, which Cilium parts record and collect flows, and what each field of a flow tells you.

## What a flow is

A flow is Hubble's record of one network event that Cilium saw. Cilium runs small eBPF programs in the Linux kernel of every node. eBPF is a kernel feature that runs checked programs on events such as "a packet arrived on this interface". Cilium's programs forward packets, translate Service addresses and enforce NetworkPolicies, and they report what they did to the Cilium agent on the same node.

Hubble turns those reports into flows. A flow says, for one packet or one connection event:

- where it came from, and where it was going;
- which protocol and ports it used;
- whether Cilium let it pass or dropped it, and why;
- when it happened, and on which node.

A flow is not a full packet capture. It holds the headers that matter for an audit, not the payload. It is also not stored forever, as you will see below.

## The Hubble parts

Hubble is built into Cilium. You turn it on with Helm values, and each part runs in `kube-system`:

- **Hubble server.** It runs inside every Cilium agent pod, the `cilium-agent` container of the DaemonSet `cilium`. It keeps the recent flows of its own node in a ring buffer, a fixed-size list in memory where each new flow pushes out the oldest one. The Helm value `hubble.eventBufferCapacity` sets the size; the chart's default is 4095 flows per node. The server also listens on port 4244, so that Hubble Relay can ask it for flows.
- **The `hubble` command-line tool.** The Cilium agent image contains it. When you run `hubble` inside an agent pod with `kubectl exec`, it talks to that agent's Hubble server, so it shows the flows of that one node.
- **Hubble Relay.** The Deployment `hubble-relay` asks the Hubble server of every node and offers all their flows through one API. The Helm value `hubble.relay.enabled` turns it on; it is off by default. Its Service `hubble-relay` listens on port 80.
- **Hubble UI.** The Deployment `hubble-ui` is a web interface that reads flows from Hubble Relay and draws them as a service map and a flow list. The Helm value `hubble.ui.enabled` turns it on. Its Service `hubble-ui` listens on port 80.
- **Hubble metrics.** When the Helm value `hubble.metrics.enabled` lists metrics, each agent also counts flows and serves the counters on port 9965. The next pages cover them.

![Diagram: where Hubble flows come from and where they go](images/hubble-parts.svg)

Two facts follow from this design and matter in every audit. First, one agent sees only its own node. A NetworkPolicy that blocks incoming traffic is enforced on the node of the receiving pod, so the dropped flow is recorded there, not on the sender's node. Second, the buffer is small. On a busy node, 4095 flows may cover only a few seconds or minutes. Hubble answers "what is happening now", not "what happened last week". For long-term records you export flows or metrics to another system.

Check that the parts are running in your playground:

```sh
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
kubectl -n kube-system get deployment hubble-relay hubble-ui
kubectl -n kube-system exec ds/cilium -c cilium-agent -- hubble status
```

`ds/cilium` tells `kubectl` to pick one pod of the DaemonSet. `hubble status` reports the health of that agent's Hubble server and how many flows it currently holds out of its maximum.

## The fields of a flow

Every flow has the same fields. These are the ones you use most in an audit. The names are the JSON field names, which you will print on the next page.

| Field | What it holds |
| --- | --- |
| `time` | When Cilium saw the event |
| `node_name` | The node whose agent recorded the flow |
| `source`, `destination` | The two endpoints: `namespace`, `pod_name`, `labels` and the security `identity` |
| `IP` | The source and destination IP addresses |
| `l4` | The protocol and ports, for example `TCP` with `source_port`, `destination_port` and the TCP flags |
| `verdict` | What Cilium did with the packet |
| `drop_reason_desc` | For a dropped flow, why Cilium dropped it, for example `POLICY_DENIED` |
| `traffic_direction` | `INGRESS` or `EGRESS`, seen from the pod where Cilium recorded the flow |
| `l7` | HTTP, DNS or Kafka details, only when Cilium's L7 proxy handled the traffic |

The security identity needs a word. Cilium does not decide policy by IP address. It gives every distinct set of pod labels a number, the identity, and its eBPF programs compare identities. Traffic from outside the cluster gets a reserved identity such as `world`. Because pods with the same labels share an identity, a flow tells you which kind of pod sent the traffic even when the pod has since been replaced.

### The verdict

The `verdict` field has one of a fixed set of values. The two you meet in almost every audit are:

- `FORWARDED`: Cilium let the packet pass.
- `DROPPED`: Cilium threw the packet away. The sender gets no answer and usually waits for a timeout.

The other values are `ERROR`, `AUDIT`, `REDIRECTED`, `TRACED` and `TRANSLATED`. `REDIRECTED` means Cilium sent the packet to a proxy, for example its L7 proxy. `AUDIT` appears when a policy runs in audit mode: Cilium reports that it would have dropped the packet but lets it pass.

### The drop reason

A drop has a reason. In JSON, `drop_reason_desc` holds a name such as `POLICY_DENIED`. In the default text output of `hubble`, the same reason appears in words, such as `Policy denied`. A NetworkPolicy drop is `POLICY_DENIED`. Other reasons point to problems that no policy caused, for example a packet that Cilium cannot route. So the reason tells you whether a policy is behind the drop before you open any policy.

![Diagram: the parts of a dropped flow](images/dropped-flow-fields.svg)

### Layer 7

By default, Cilium sees layer 3 and layer 4: addresses, protocols and ports. It sees HTTP methods, paths and DNS names only for traffic that goes through its L7 proxy, which happens when a CiliumNetworkPolicy has L7 rules for that traffic. Without such a rule, the `l7` field is empty and the flow tells you "TCP to port 80", not "GET /admin". Plain Kubernetes NetworkPolicies have no L7 rules, so in this module every flow is a layer 3 and 4 flow.

You now know where flows come from and how to read one. The next page shows how to find the few flows you need among thousands.

## Common pitfalls

> [!WARNING]
> `hubble` inside an agent pod shows only the node of that agent. An empty answer from one agent does not mean nothing was dropped; ask every agent or use Hubble Relay. Hubble keeps only the last few thousand flows per node, so read the flows soon after the event, not hours later. An empty `l7` field is normal: Cilium sees HTTP paths and DNS names only for traffic that its L7 proxy handles.
