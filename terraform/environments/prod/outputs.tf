output "resource_group_name" { value = module.network.resource_group_name }
output "location" { value = var.location }
output "vnet_id" { value = module.network.vnet_id }
output "acr_name" { value = module.acr.name }
output "acr_login_server" { value = module.acr.login_server }
output "aks_name" { value = module.aks.name }
output "jenkins_public_ip" { value = module.jenkins.public_ip }
