# Overview: Auditing Network Flows With Hubble (Playground)

This is a playground, not a lab. It starts a fresh kind cluster (Kubernetes v1.37.0) with one control-plane node and one worker node, installs Cilium 1.21.0-pre.4 as the network plugin, starts the example workloads and waits. There is no task, no `astrona submit` and no pass or fail.

Connect to it first. A kubeconfig is the file that tells `kubectl` which cluster and credentials to use.

```sh
export KUBECONFIG="$(astrona kubeconfig ats-087-playground-030-05)"
```

## What is in the cluster

| Namespace | Object | What it is |
| --- | --- | --- |
| `kube-system` | DaemonSet `cilium` | One Cilium agent per node. Each agent runs a Hubble server and contains the `hubble` command-line tool |
| `kube-system` | Deployment `hubble-relay` and Service `hubble-relay` (port 80) | Collects the flows of every node's Hubble server |
| `kube-system` | Deployment `hubble-ui` and Service `hubble-ui` (port 80) | The Hubble web interface, which reads flows from Hubble Relay |
| `kube-system` | Service `hubble-metrics` (port 9965) | Selects the Cilium agents, which serve the Hubble metrics `drop`, `tcp`, `flow` and `icmp` |
| `monitoring` | Deployment `prometheus` and Service `prometheus` (port 9090) | A Prometheus server that scrapes every endpoint of `hubble-metrics` as the job `hubble` |
| `starfleet` | Deployment `probe` and Service `probe` (port 9898) | A podinfo web server |
| `starfleet` | NetworkPolicy `probe-ingress` | Lets only pods in `starfleet` reach `probe` on TCP port 9898 |
| `starfleet` | Pod `fetcher` | A client that calls `probe` every few seconds. Its flows are forwarded |
| `outpost` | Pod `drifter` | A client that calls `probe` every few seconds. The policy drops its flows |

The **Hubble UI** browser tab opens the Hubble web interface, forwarded from the Service `hubble-ui` in `kube-system`. Pick a namespace to see its service map and the list of flows with their verdicts.

The **Prometheus** browser tab opens the Prometheus web interface, forwarded from the Service `prometheus` in `monitoring`. Use its query page for the `hubble_` metrics and its **Status** pages to see the `hubble` targets.

## Practice tasks

- Run `kubectl -n kube-system exec ds/cilium -c cilium-agent -- hubble status` and read how many flows the agent keeps.
- Run `hubble observe --namespace starfleet --last 20` in each Cilium agent pod and compare the output of the two nodes.
- Find the dropped flows from `drifter` with `--verdict DROPPED`, then print one of them with `-o json` and find the fields `verdict`, `drop_reason_desc` and `l4`.
- Filter the forwarded flows from `fetcher` with `--from-pod starfleet/fetcher --to-port 9898`.
- Open the Hubble UI tab, select `starfleet` and find the `drifter` flows in the flow list.
- In the Prometheus tab, query `sum by (reason) (rate(hubble_drop_total[2m]))` and `sum by (verdict) (rate(hubble_flows_processed_total[2m]))`.
