---
exam_objectives:
- Auditing Traffic with Logs
---
# Starting Environment

The cluster has two nodes and uses Cilium 1.21.0-pre.4, installed with Helm as the release `cilium` in `kube-system`. Hubble, Hubble Relay and Hubble UI are on. Hubble metrics are off.

The namespace `starfleet-087-030-05-01` runs the Deployment `vault` and the Service `vault`. The `vault` pod serves HTTP on TCP port 9898 and Prometheus metrics on TCP port 9797, and the Service exposes both ports. The NetworkPolicy `vault-ingress` selects the `vault` pods. The same namespace runs the client pod `courier`. The namespace `outpost-087-030-05-01` runs the client pods `surveyor` and `scanner`. Every client calls `vault` every few seconds with `curl`.

The Hubble UI is open in a browser tab of the lab.
