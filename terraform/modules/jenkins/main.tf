resource "azurerm_public_ip" "jenkins" {
  name                = "${var.project_name}-jenkins-ip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}
resource "azurerm_network_security_group" "jenkins" {
  name                = "${var.project_name}-jenkins-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  security_rule {
    name                       = "jenkins-http"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "8080"
    source_address_prefix      = var.operator_cidr
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "ssh"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.operator_cidr
    destination_address_prefix = "*"
  }
}
resource "azurerm_network_interface" "jenkins" {
  name                = "${var.project_name}-jenkins-nic"
  location            = var.location
  resource_group_name = var.resource_group_name
  ip_configuration {
    name                          = "primary"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.jenkins.id
  }
}
resource "azurerm_network_interface_security_group_association" "jenkins" {
  network_interface_id      = azurerm_network_interface.jenkins.id
  network_security_group_id = azurerm_network_security_group.jenkins.id
}
resource "azurerm_user_assigned_identity" "jenkins" {
  name                = "${var.project_name}-jenkins"
  location            = var.location
  resource_group_name = var.resource_group_name
}
resource "azurerm_role_assignment" "jenkins_acr_push" {
  scope                = var.acr_id
  role_definition_name = "AcrPush"
  principal_id         = azurerm_user_assigned_identity.jenkins.principal_id
}
resource "azurerm_linux_virtual_machine" "jenkins" {
  name                            = "${var.project_name}-jenkins"
  computer_name                   = "jenkins"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.jenkins.id]
  admin_ssh_key {
    username   = "azureuser"
    public_key = var.ssh_public_key
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    disk_size_gb         = 64
  }
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.jenkins.id]
  }
  custom_data = base64encode(file("${path.module}/jenkins-bootstrap.sh"))
}
