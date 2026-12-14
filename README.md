# Azure infrastructure

Terraform in `terraform/environments/prod` provisions an Azure resource group, virtual network with AKS and Jenkins subnets, Azure Container Registry, AKS with managed ACR pull access, and a Jenkins VM with ACR push access. Jenkins SSH and the Jenkins web UI are restricted to `operator_cidr`; the AKS API is restricted to the same address.

## Provision

1. Install Terraform 1.6+ and Azure CLI, then authenticate with `az login`.
2. Copy `terraform/environments/prod/terraform.tfvars.example` to `terraform/environments/prod/terraform.tfvars`. Set your subscription ID, current public IP as a `/32`, and Jenkins SSH public key. ACR names are globally unique; change `project_name` if the generated name is already taken.
3. From `terraform/environments/prod`, run `terraform init`, `terraform plan`, and `terraform apply`.

The Terraform identity needs permission to create resource groups, network resources, registries, clusters, virtual machines, role assignments, and managed identities in the subscription. Store the generated Terraform state securely because it contains AKS credentials.

## Azure DevOps pipeline

The app repository's `azure-pipelines.yml` publishes images to ACR and checks out this repository to run `scripts/deploy-aks.sh`. Configure its `sd6205-azure-arm` Azure Resource Manager service connection and GitHub service connection `github.com_bug1422`, then authorize them for the pipeline. The `sd6205-azure` variable group must define `ACR_NAME`, `AZURE_RESOURCE_GROUP`, and `AKS_NAME`; use the corresponding Terraform outputs. Grant the service connection permission to read ACR and retrieve AKS credentials, and Kubernetes permissions to apply resources in the cluster.

## Cluster add-ons

`kubernetes/aks` contains the application base, Azure Disk CSI storage class, Grafana dashboard, and Prometheus ServiceMonitor. Install the `kube-prometheus-stack` chart with `kubernetes/aks/monitoring/prometheus/azure/values.yaml` and Grafana values with `kubernetes/aks/monitoring/grafana/values.yaml`. The deployment pipeline applies the app and dashboard resources after publishing each commit image.

Jenkins is available at `http://<jenkins_public_ip>:8080` and SSH at port 22. Both are limited to `operator_cidr`. The VM has a user assigned managed identity with ACR push permission; jobs can authenticate with `az login --identity` and `az acr login --name <acr_name>`.
