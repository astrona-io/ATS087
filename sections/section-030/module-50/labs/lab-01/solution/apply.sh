#!/usr/bin/env bash
set -euo pipefail
context="${ASTRONA_KUBE_CONTEXT:-kind-astro-ats-087-lab-030-05-01}"
if [[ "$(kubectl config current-context)" != "$context" ]]; then
  printf 'Refusing to operate on another Kubernetes context\n' >&2
  exit 1
fi
solution_directory="$(cd "$(dirname "$0")" && pwd)"
kubectl apply -f "$solution_directory/configmap-flow-audit.yaml"
chart_directory="$(mktemp -d)"
chart="$chart_directory/cilium-1.21.0-pre.4.tgz"
curl -fsSLo "$chart" https://helm.cilium.io/cilium-1.21.0-pre.4.tgz
printf '%s  %s\n' c913f29730b65d916433a19eed24c557db2c6fa75d4039e03895f0aa09f51bb2 "$chart" | shasum -a 256 -c - >/dev/null
helm upgrade cilium "$chart" \
  --namespace kube-system \
  --reuse-values \
  --set hubble.metrics.enabled="{drop,flow}" \
  --wait --timeout 10m
kubectl -n kube-system rollout restart daemonset/cilium
kubectl -n kube-system rollout status daemonset/cilium --timeout=300s
