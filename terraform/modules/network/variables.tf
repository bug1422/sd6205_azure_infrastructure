variable "project_name" { type = string }
variable "environment" {
  type    = string
  default = "prod"
}
variable "location" { type = string }
variable "vnet_cidr" { type = string }
variable "aks_cidr" { type = string }
