# Azure infrastructure

Terraform in `terraform/environments/prod` provisions an Azure resource group, virtual network with an AKS subnet, Azure Container Registry, and AKS with managed ACR pull access. Azure DevOps handles image publishing and application deployment.

## Provision

1. Install Terraform 1.6+ and Azure CLI, then authenticate with `az login`.
2. Copy `terraform/environments/prod/terraform.tfvars.example` to `terraform/environments/prod/terraform.tfvars` and set your subscription ID. ACR names are globally unique; set `acr_name` to an available lowercase alphanumeric name.
3. From `terraform/environments/prod`, run `terraform init`, `terraform plan`, and `terraform apply`.

The Terraform identity needs permission to create resource groups, network resources, registries, clusters, role assignments, and managed identities in the subscription. Store the generated Terraform state securely because it contains AKS credentials.

## Azure DevOps pipeline

The app repository's `azure-pipelines.yml` publishes images to ACR and checks out this repository to run `scripts/deploy-aks.sh`. Configure its `sd6205-azure-arm` Azure Resource Manager service connection and GitHub service connection `github.com_bug1422`, then authorize them for the pipeline. The `sd6205-azure` variable group must define `ACR_NAME`, `AZURE_RESOURCE_GROUP`, and `AKS_NAME`; use the corresponding Terraform outputs. Grant the service connection `AcrPush` permission on ACR, permission to retrieve AKS credentials, and Kubernetes permissions to apply resources in the cluster.

## Cluster add-ons

`kubernetes/aks` contains the application base, Azure Disk CSI storage class, Grafana dashboard, and Prometheus ServiceMonitor. Install the `kube-prometheus-stack` chart with `kubernetes/aks/monitoring/prometheus/azure/values.yaml` and Grafana values with `kubernetes/aks/monitoring/grafana/values.yaml`. The deployment pipeline applies the app and dashboard resources after publishing each commit image.
