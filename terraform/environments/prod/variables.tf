variable "subscription_id" {
  type        = string
  description = "Azure subscription ID used by Terraform."
}
variable "project_name" {
  type    = string
  default = "sd6205-msa"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,18}[a-z0-9]$", var.project_name))
    error_message = "Use a 3-20 character lowercase Azure resource prefix."
  }
}
variable "environment" {
  type    = string
  default = "prod"
}
variable "location" {
  type    = string
  default = "Southeast Asia"
}
variable "vnet_cidr" {
  type    = string
  default = "10.62.0.0/16"
}
variable "aks_subnet_cidr" {
  type    = string
  default = "10.62.0.0/20"
}
variable "acr_name" {
  type        = string
  description = "Globally unique Azure Container Registry name (5-50 lowercase alphanumeric characters)."
  default     = "sd6205msaacr"
  validation {
    condition     = can(regex("^[a-z0-9]{5,50}$", var.acr_name))
    error_message = "ACR names must contain 5-50 lowercase letters and numbers."
  }
}
variable "aks_admin_group_object_ids" {
  type        = list(string)
  description = "Microsoft Entra group object IDs allowed to administer AKS through Azure RBAC."
  default     = []
}
variable "kubernetes_version" {
  type        = string
  default     = "1.37"
  description = "AKS Kubernetes minor version available in the selected region."
}
variable "node_count" {
  type    = number
  default = 2
}
variable "node_vm_size" {
  type    = string
  default = "Standard_D4as_v6"
}
