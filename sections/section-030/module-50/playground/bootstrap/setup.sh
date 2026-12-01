#!/usr/bin/env bash
# Installs Cilium 1.21.0-pre.4 with Hubble, Hubble Relay, Hubble UI and Hubble
# metrics, then creates Prometheus and the example workloads.
# Cilium needs a rootful container engine: it mounts the BPF filesystem.
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-playground-030-05}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
bootstrap_directory="$(cd "$(dirname "$0")" && pwd)"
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
  --set hubble.metrics.enabled="{drop,tcp,flow,icmp}" \
  --wait --timeout 10m
kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
kubectl wait nodes --all --for=condition=Ready --timeout=300s
kubectl -n kube-system rollout status deployment/hubble-relay --timeout=300s
kubectl -n kube-system rollout status deployment/hubble-ui --timeout=300s
kubectl apply -f "$bootstrap_directory/manifests/start.yaml"
kubectl -n monitoring rollout status deployment/prometheus --timeout=300s
kubectl -n starfleet rollout status deployment/probe --timeout=300s
kubectl -n starfleet wait --for=condition=Ready pod/fetcher --timeout=300s
kubectl -n outpost wait --for=condition=Ready pod/drifter --timeout=300s
