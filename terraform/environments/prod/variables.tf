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
variable "operator_cidr" {
  type        = string
  description = "Single public IPv4 CIDR allowed to SSH to Jenkins and access the AKS API."
  validation {
    condition     = can(cidrnetmask(var.operator_cidr)) && can(regex("/32$", var.operator_cidr))
    error_message = "Use a single public IPv4 address with /32."
  }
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
  default = "Standard_B2s"
}
variable "jenkins_vm_size" {
  type    = string
  default = "Standard_B2s"
}
variable "jenkins_ssh_public_key" {
  type        = string
  description = "SSH public key installed on the Jenkins VM."
}
