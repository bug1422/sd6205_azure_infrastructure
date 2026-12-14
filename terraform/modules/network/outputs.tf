output "resource_group_name" { value = azurerm_resource_group.main.name }
output "aks_subnet_id" { value = azurerm_subnet.aks.id }
output "jenkins_subnet_id" { value = azurerm_subnet.jenkins.id }
output "vnet_id" { value = azurerm_virtual_network.main.id }
