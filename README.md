# Azure infrastructure

Terraform in `terraform/environments/prod` provisions a resource group, VNet and AKS subnet, Azure Container Registry (ACR), and an Azure Kubernetes Service (AKS) cluster. The AKS kubelet identity receives `AcrPull`; Azure DevOps builds and pushes the application images, then deploys them to AKS.

## Requirements and provisioning

Install Terraform 1.6 or newer and Azure CLI. Sign in and select the intended subscription:

```powershell
az login
az account set --subscription "<subscription-id>"
az account show --output table
```

Copy `terraform/environments/prod/terraform.tfvars.example` to `terraform/environments/prod/terraform.tfvars`, set `subscription_id`, and review `location`, `acr_name`, and `aks_admin_group_object_ids`. ACR names must be globally unique and contain lowercase letters and numbers. The administrator group IDs are Microsoft Entra group object IDs; add a group if you need your operators to administer AKS through Azure RBAC.

From `terraform/environments/prod`, run:

```powershell
terraform init
terraform plan
terraform apply
```

The Terraform identity needs permission to create the Azure resources and role assignments in the plan. Terraform grants the AKS kubelet identity `AcrPull`; it does **not** grant the Azure DevOps service connection access to ACR or Kubernetes. Keep Terraform state protected because it contains infrastructure details and AKS credentials.

Useful outputs:

```powershell
terraform output
terraform output -raw resource_group_name
terraform output -raw acr_name
terraform output -raw aks_name
```

## Azure DevOps pipeline

The application repository's `azure-pipelines.yml` builds backend and frontend images tagged with the source commit SHA, pushes them to ACR, then checks out this repository's `main` branch and runs `scripts/deploy-aks.sh`. The Deploy stage installs `kubectl` and `kubelogin`; the script gets AKS credentials and converts kubeconfig to Azure CLI authentication before applying `kubernetes/aks`.

Configure and authorize these Azure DevOps resources:

- Azure Resource Manager service connection `sd6205-azure-arm`.
- GitHub service connection `github.com_bug1422` for this repository.
- Variable group `sd6205-azure` with `ACR_NAME`, `AZURE_RESOURCE_GROUP`, and `AKS_NAME`, using the Terraform outputs. `APP_SHA` comes from `Build.SourceVersion`.

The service connection identity needs `Reader` and `AcrPush` on the registry, plus `Azure Kubernetes Service Cluster User Role` on the AKS cluster to retrieve credentials. It also needs Kubernetes authorization. Since the deployment script creates the `msa-azure` namespace and applies cluster-scoped and namespaced resources, `Azure Kubernetes Service RBAC Cluster Admin` at the cluster scope works but grants broad cluster-wide access. An administrator must assign these roles; Terraform does not currently create pipeline identity role assignments. Allow time for role assignment propagation and rerun the pipeline to refresh credentials.

The service connection must be allowed to access the GitHub repository and the variable group. The deployment assumes the `kube-prometheus-stack` CRDs and Grafana Secret described below are already installed, because `kubectl apply -k kubernetes/aks` includes a `ServiceMonitor` and Grafana dashboard ConfigMap.

## Application Secret and Kubernetes deployment

The application manifests use namespace `msa-azure`. Before the first deployment, create `app-mongo` in that namespace with matching MongoDB initialization credentials and backend connection URI. Do not commit Secret values to Git. Example PowerShell flow:

```powershell
$mongoUser = Read-Host "MongoDB root username"
$mongoPassword = Read-Host "MongoDB root password"
$escapedPassword = [uri]::EscapeDataString($mongoPassword)
$mongoUri = "mongodb://${mongoUser}:${escapedPassword}@mongo:27017/TodoApp?authSource=admin"

kubectl create namespace msa-azure --dry-run=client -o yaml | kubectl apply -f -
kubectl -n msa-azure create secret generic app-mongo `
  --from-literal="MONGO_INITDB_ROOT_USERNAME=$mongoUser" `
  --from-literal="MONGO_INITDB_ROOT_PASSWORD=$mongoPassword" `
  --from-literal="MONGODB_URI=$mongoUri"

Remove-Variable mongoPassword,escapedPassword,mongoUri
```

MongoDB stores initialization credentials on its persistent volume. Changing the Secret later does not change credentials in an already initialized database; update the database credentials deliberately before changing the Secret.

## Monitoring add-on

Install `kube-prometheus-stack` before deploying `kubernetes/aks`, so the `ServiceMonitor` CRD exists. The Grafana values reference an existing `grafana-admin` Secret; create it in `monitoring` first:

```powershell
kubectl create namespace monitoring
$grafanaPassword = Read-Host "Grafana admin password"
kubectl -n monitoring create secret generic grafana-admin `
  --from-literal=admin-user=admin `
  --from-literal="admin-password=$grafanaPassword"
Remove-Variable grafanaPassword

helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack `
  --namespace monitoring `
  --values .\kubernetes\aks\monitoring\prometheus\azure\values.yaml `
  --values .\kubernetes\aks\monitoring\grafana\values.yaml `
  --wait --timeout 10m
```

Run the Helm command from this repository root. The release name `prometheus` matches the `release: prometheus` label on the ServiceMonitor. Verify installation with:

```powershell
kubectl get crd servicemonitors.monitoring.coreos.com
kubectl get servicemonitor -A
kubectl -n monitoring get pods
```

## Troubleshooting and access

- `ImagePullBackOff`: check that the image tag exists in ACR and that the service connection can push to the registry; the AKS kubelet identity needs `AcrPull`.
- `kubelogin not found`: confirm the pipeline's CLI install step ran and the deploy script converts kubeconfig after `az aks get-credentials`.
- Kubernetes `Forbidden`: verify the service connection's AKS RBAC role and cluster scope, and that the pipeline uses the expected service connection identity.
- No Prometheus backend target: verify the `ServiceMonitor` is in `msa-azure`, the backend Service has ready endpoints, and the Prometheus Operator CRD is installed.

To use the UIs locally, forward their services while keeping the PowerShell window open:

```powershell
kubectl -n monitoring port-forward svc/prometheus-kube-prometheus-prometheus 9090:9090
kubectl -n monitoring port-forward svc/prometheus-grafana 3000:80
```

Open Prometheus at `http://localhost:9090` or Grafana at `http://localhost:3000`.
