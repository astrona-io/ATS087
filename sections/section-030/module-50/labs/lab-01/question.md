# Find Dropped Flows With Hubble

Something in the cluster keeps calling the `vault` Service in namespace `starfleet-087-030-05-01`, and Cilium drops that traffic. Find the dropped flows with Hubble, record what you found, and turn on Hubble metrics so the next drop shows up in monitoring.

1. Create a ConfigMap named `flow-audit` in `starfleet-087-030-05-01`. In the key `source-pod`, write the source of the dropped flows to `vault` as `<namespace>/<pod>`.
2. In the same ConfigMap, write the destination port of those flows in the key `destination-port` and the drop reason Hubble shows for them in the key `drop-reason`.
3. Enable the Hubble metrics `drop` and `flow` on the Cilium Helm release `cilium` in `kube-system` (chart version 1.21.0-pre.4), so that the Cilium agents export `hubble_drop_total` and `hubble_flows_processed_total`.

Do not change the NetworkPolicy `vault-ingress`, the workloads or any other Cilium setting.
