#!/usr/bin/env bash
set -euo pipefail
: "${APP_SHA:?APP_SHA is required}"
: "${ACR_NAME:?ACR_NAME is required}"
: "${AKS_NAME:?AKS_NAME is required}"
: "${AZURE_RESOURCE_GROUP:?AZURE_RESOURCE_GROUP is required}"
[[ $APP_SHA =~ ^[0-9a-f]{40}$ ]] || { echo 'APP_SHA must be a 40-character commit SHA' >&2; exit 1; }
registry=$(az acr show --name "$ACR_NAME" --resource-group "$AZURE_RESOURCE_GROUP" --query loginServer -o tsv)
az aks get-credentials --name "$AKS_NAME" --resource-group "$AZURE_RESOURCE_GROUP" --overwrite-existing
kubelogin convert-kubeconfig -l azurecli
kubectl create namespace msa-gitops --dry-run=client -o yaml | kubectl apply -f -
sed -i "s|image: sd6205-msa/backend$|image: $registry/todo/backend:$APP_SHA|" kubernetes/base/backend.yaml
sed -i "s|image: sd6205-msa/frontend$|image: $registry/todo/frontend:$APP_SHA|" kubernetes/base/frontend.yaml
kubectl apply -k kubernetes/aks
