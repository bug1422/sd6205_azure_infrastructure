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
  project_name        = var.project_name
  location            = var.location
  resource_group_name = module.network.resource_group_name
}

module "aks" {
  source              = "../../modules/aks"
  project_name        = var.project_name
  location            = var.location
  resource_group_name = module.network.resource_group_name
  subnet_id           = module.network.aks_subnet_id
  acr_id              = module.acr.id
  kubernetes_version  = var.kubernetes_version
  node_count          = var.node_count
  node_vm_size        = var.node_vm_size
  operator_cidr       = var.operator_cidr
  depends_on          = [module.acr]
}

module "jenkins" {
  source              = "../../modules/jenkins"
  project_name        = var.project_name
  location            = var.location
  resource_group_name = module.network.resource_group_name
  subnet_id           = module.network.jenkins_subnet_id
  operator_cidr       = var.operator_cidr
  vm_size             = var.jenkins_vm_size
  acr_id              = module.acr.id
  ssh_public_key      = var.jenkins_ssh_public_key
}
