# Auditing Network Flows With Hubble

A NetworkPolicy blocks traffic without a word. The sending pod sees a timeout, the receiving pod sees nothing, and neither writes a log line. DNS logs and proxy access logs do not help either, because the packet never reached a proxy.

The network plugin is the one part of the cluster that sees every packet and decides whether it may pass. Cilium is a network plugin that can record those decisions. Its observability layer, Hubble, keeps a record of each network flow: who sent it, who should have received it, on which port, and whether Cilium forwarded or dropped it. For a dropped flow, Hubble also records the reason.

In this module, you read those records with the `hubble` command-line tool and the Hubble web interface, filter them down to the flows that matter for an audit, and turn on Hubble metrics so that drops also show up in Prometheus.

## What you will learn

After this module, you can:

- explain what a Hubble flow is and name the Cilium parts that record, collect and show flows;
- read the source, the destination, the port, the verdict and the drop reason of a flow;
- run `hubble observe` inside a Cilium agent pod and know which node's flows it shows;
- filter flows by namespace, pod, verdict, protocol and port, and print them as JSON;
- find dropped flows in the Hubble UI service map and flow list;
- turn on Hubble metrics with Helm and read `hubble_drop_total` and `hubble_flows_processed_total`.

## How the module is laid out

You start with **Cilium And The Hubble Flow Record**, which explains where flows come from and what each field of a flow means. **Filtering Flows With Hubble Observe** then narrows the flow list to one pod, one verdict or one port and prints the result as JSON. **Hubble UI And Flow Metrics** shows the same flows in a browser and turns them into counters that Prometheus can scrape.

## Before you start

You should know pods, Services, NetworkPolicies, Helm and `kubectl exec`. A NetworkPolicy selects pods and lists the traffic they accept; once a pod is selected for ingress, every other incoming connection is dropped. You should also know what a TCP port is and what Prometheus does with a metrics endpoint.

## Your playground

Your playground is a `kind` cluster with one control-plane node and one worker node that runs Kubernetes v1.37. Cilium 1.21.0-pre.4 is its network plugin, installed with Helm, with Hubble, Hubble Relay, Hubble UI and Hubble metrics turned on. Cilium needs a container engine that runs as root, because the agent mounts the BPF file system. The cluster already runs these workloads:

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | DaemonSet `cilium` | One Cilium agent per node, each with a Hubble server and the `hubble` tool |
| `kube-system` | Deployments `hubble-relay` and `hubble-ui` | Collect the flows of every node and show them in a browser |
| `monitoring` | Deployment `prometheus` | Scrapes the Hubble metrics of every agent |
| `starfleet` | Deployment `probe` and NetworkPolicy `probe-ingress` | A web server on port 9898 that accepts only pods from `starfleet` |
| `starfleet` | Pod `fetcher` | A client that calls `probe`; its flows are forwarded |
| `outpost` | Pod `drifter` | A client that calls `probe`; its flows are dropped |

The playground opens two browser tabs: **Hubble UI** and **Prometheus**. `kubectl` already points at the playground cluster. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
