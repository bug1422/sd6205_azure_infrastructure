module "network" {
  source       = "../../modules/network"
  project_name = var.project_name
  environment  = var.environment
  location     = var.location
  vnet_cidr    = var.vnet_cidr
  aks_cidr     = var.aks_subnet_cidr
}

module "acr" {
  source              = "../../modules/acr"
  acr_name            = var.acr_name
  location            = var.location
  resource_group_name = module.network.resource_group_name
}

module "aks" {
  source                     = "../../modules/aks"
  project_name               = var.project_name
  location                   = var.location
  resource_group_name        = module.network.resource_group_name
  subnet_id                  = module.network.aks_subnet_id
  acr_id                     = module.acr.id
  kubernetes_version         = var.kubernetes_version
  node_count                 = var.node_count
  node_vm_size               = var.node_vm_size
  aks_admin_group_object_ids = var.aks_admin_group_object_ids
}
