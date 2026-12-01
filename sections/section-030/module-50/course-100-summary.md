# Summary

Cilium enforces NetworkPolicies in eBPF programs on every node, and Hubble records what those programs did as flows. A flow holds the source and the destination with their namespace, pod, labels and security identity, the protocol and ports, the verdict and, for a drop, the drop reason. `FORWARDED` means Cilium let the packet pass and `DROPPED` means it threw the packet away. A NetworkPolicy drop has the reason `POLICY_DENIED`, which the text output of `hubble` writes as `Policy denied`. Layer 7 details such as HTTP paths appear only for traffic that Cilium's L7 proxy handles.

The Hubble server runs inside each Cilium agent and keeps only the recent flows of its own node, 4095 by default. The `hubble` tool inside an agent pod reads that one node, so a search for a drop must ask every agent, or ask Hubble Relay, which collects the flows of all nodes. An ingress drop is recorded on the node of the receiving pod.

`hubble observe` filters flows with options that combine with AND: `--namespace`, `--from-namespace` and `--to-namespace`, `--pod`, `--from-pod` and `--to-pod` with a `<namespace>/<pod>` prefix, `--verdict`, `--drop-reason-desc`, `--protocol`, `--port` and `--to-port`. `--last`, `--since` and `--follow` choose the time, and `-o json` prints each flow with its field names for scripts and reports.

The Hubble UI reads from Relay and shows a service map and a flow list for one namespace. Hubble metrics, chosen with the Helm value `hubble.metrics.enabled`, turn flows into Prometheus counters such as `hubble_flows_processed_total` and `hubble_drop_total` on port 9965, behind the headless Service `hubble-metrics`. After a `helm upgrade` with `--reuse-values`, restart the agents so that they load the new list.

- Look for drops with `--verdict DROPPED` in every agent, or in the Hubble UI.
- Record the source pod, the destination port and the drop reason from the flow, preferably from `-o json`.
- Use `hubble_drop_total` by `reason` to see when drops start, and Hubble flows to see who causes them.

<!-- astrona:playground:destroy -->
