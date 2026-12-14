output "name" { value = azurerm_kubernetes_cluster.main.name }
output "resource_group_name" { value = var.resource_group_name }
output "kube_config_raw" {
  value     = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive = true
}
