#!/usr/bin/env bash
# Rend le composant fictif avec chaque cas de test et valide les manifestes contre le schéma Kubernetes.
# Prérequis : helm et docker. Usage : bash tests/run.sh
set -euo pipefail
shopt -s nullglob
cd "$(dirname "$0")/.."
CHART=tests/component
KUBECONFORM_IMAGE=ghcr.io/yannh/kubeconform:v0.6.7
validate() { docker run -i --rm "$KUBECONFORM_IMAGE" -strict -summary -; }

helm dependency update "$CHART" >/dev/null
helm lint "$CHART"
echo "Valeurs par défaut"
helm template ci "$CHART" | validate
for values in "$CHART"/ci/*-values.yaml; do
  echo "$values"
  helm template ci "$CHART" -f "$values" | validate
done
for values in "$CHART"/ci/*-invalid.yaml; do
  if helm template ci "$CHART" -f "$values" >/dev/null 2>&1; then
    echo "$values : devrait être refusé" >&2
    exit 1
  fi
  echo "$values : refusé, comme attendu"
done

# Les valeurs fausses, nulles ou vides doivent remplacer celles de la library
overrides=$(helm template ci "$CHART" -f "$CHART/ci/overrides-values.yaml")
grep -q "replicas: 0" <<<"$overrides"
grep -q "readOnlyRootFilesystem: false" <<<"$overrides"
echo "Surcharges prises en compte"
