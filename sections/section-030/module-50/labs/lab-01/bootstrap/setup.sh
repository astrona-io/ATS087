#!/usr/bin/env bash
# Installs Cilium 1.21.0-pre.4 with Hubble, Hubble Relay and Hubble UI, but without
# Hubble metrics, then starts the vault server and three clients. One client
# keeps calling a port the vault-ingress NetworkPolicy does not allow.
# Cilium needs a rootful container engine: it mounts the BPF filesystem.
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-05-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
chart_directory="$(mktemp -d)"
chart="$chart_directory/cilium-1.21.0-pre.4.tgz"
curl -fsSLo "$chart" https://helm.cilium.io/cilium-1.21.0-pre.4.tgz
printf '%s  %s\n' c913f29730b65d916433a19eed24c557db2c6fa75d4039e03895f0aa09f51bb2 "$chart" | shasum -a 256 -c - >/dev/null
helm upgrade --install cilium "$chart" \
  --namespace kube-system \
  --set operator.replicas=1 \
  --set ipam.mode=kubernetes \
  --set kubeProxyReplacement=false \
  --set image.useDigest=false \
  --set operator.image.useDigest=false \
  --set envoy.image.useDigest=false \
  --set hubble.enabled=true \
  --set hubble.relay.enabled=true \
  --set hubble.relay.image.useDigest=false \
  --set hubble.ui.enabled=true \
  --set hubble.ui.frontend.image.useDigest=false \
  --set hubble.ui.backend.image.useDigest=false \
  --wait --timeout 10m
kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
kubectl wait nodes --all --for=condition=Ready --timeout=300s
kubectl -n kube-system rollout status deployment/hubble-relay --timeout=300s
kubectl -n kube-system rollout status deployment/hubble-ui --timeout=300s
kubectl apply -f "$lab_directory/bootstrap/manifests/start.yaml"
kubectl -n starfleet-087-030-05-01 rollout status deployment/vault --timeout=300s
kubectl -n starfleet-087-030-05-01 wait --for=condition=Ready pod/courier --timeout=300s
kubectl -n outpost-087-030-05-01 wait --for=condition=Ready pod/surveyor pod/scanner --timeout=300s
