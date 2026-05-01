locals {
  core_vnet_name         = "CoreServicesVnet"
  manufacturing_vnet_name   = "ManufacturingVnet"

  core_vnet_address_space      = ["10.0.0.0/16"]
  manufacturing_address_space   = ["172.16.0.0/16"]

  core_subnet_name             = "Core"
  core_subnet_prefix           = ["10.0.0.0/24"]
  perimeter_subnet_name        = "Perimeter"
  perimeter_subnet_prefix      = ["10.0.1.0/24"]

  manufacturing_subnet_name    = "Manufacturing"
  manufacturing_subnet_prefix   = ["172.16.0.0/24"]

  rt_name = "rt-CoreServices"
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "core" {
  name                = local.core_vnet_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = local.core_vnet_address_space
}

resource "azurerm_subnet" "core" {
  name                 = local.core_subnet_name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.core.name
  address_prefixes     = local.core_subnet_prefix
}

resource "azurerm_subnet" "perimeter" {
  name                 = local.perimeter_subnet_name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.core.name
  address_prefixes     = local.perimeter_subnet_prefix
}

resource "azurerm_virtual_network" "manufacturing" {
  name                = local.manufacturing_vnet_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = local.manufacturing_address_space
}

resource "azurerm_subnet" "manufacturing" {
  name                 = local.manufacturing_subnet_name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.manufacturing.name
  address_prefixes     = local.manufacturing_subnet_prefix
}

resource "azurerm_network_interface" "core_vm" {
  name                = "CoreServicesVM-nic"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.core.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface" "manufacturing_vm" {
  name                = "ManufacturingVM-nic"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.manufacturing.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_windows_virtual_machine" "core" {
  name                = "CoreServicesVM"
  computer_name       = "CoreServicesVM"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  size                = "Standard_D2s_v3"
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [azurerm_network_interface.core_vm.id]

  provision_vm_agent         = true
  allow_extension_operations  = true
  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2025-datacenter-g2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
}

resource "azurerm_windows_virtual_machine" "manufacturing" {
  name                = "ManufacturingVM"
  computer_name       = "ManufacturingVM"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  size                = "Standard_D2s_v3"
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [azurerm_network_interface.manufacturing_vm.id]

  provision_vm_agent         = true
  allow_extension_operations  = true
  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2025-datacenter-g2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
}

resource "azurerm_virtual_network_peering" "core_to_manufacturing" {
  name                      = "CoreServicesVnet-to-ManufacturingVnet"
  resource_group_name       = azurerm_resource_group.lab.name
  virtual_network_name      = azurerm_virtual_network.core.name
  remote_virtual_network_id = azurerm_virtual_network.manufacturing.id
  allow_virtual_network_access = true
  allow_forwarded_traffic   = true
}

resource "azurerm_virtual_network_peering" "manufacturing_to_core" {
  name                      = "ManufacturingVnet-to-CoreServicesVnet"
  resource_group_name       = azurerm_resource_group.lab.name
  virtual_network_name      = azurerm_virtual_network.manufacturing.name
  remote_virtual_network_id = azurerm_virtual_network.core.id
  allow_virtual_network_access = true
  allow_forwarded_traffic   = true
}

resource "azurerm_route_table" "core_services" {
  name                          = local.rt_name
  location                      = azurerm_resource_group.lab.location
  resource_group_name           = azurerm_resource_group.lab.name
  bgp_route_propagation_enabled = false
}

resource "azurerm_route" "perimeter_to_core" {
  name                   = "PerimetertoCore"
  resource_group_name    = azurerm_resource_group.lab.name
  route_table_name       = azurerm_route_table.core_services.name
  address_prefix         = "10.0.0.0/16"
  next_hop_type          = "VirtualAppliance"
  next_hop_in_ip_address = "10.0.1.7"
}

resource "azurerm_subnet_route_table_association" "perimeter" {
  subnet_id      = azurerm_subnet.perimeter.id
  route_table_id = azurerm_route_table.core_services.id
}

output "resource_group_name" {
  value       = azurerm_resource_group.lab.name
  description = "Resource group."
}

output "core_services_vnet_name" {
  value       = azurerm_virtual_network.core.name
  description = "Core services virtual network."
}

output "manufacturing_vnet_name" {
  value       = azurerm_virtual_network.manufacturing.name
  description = "Manufacturing virtual network."
}

output "core_services_vm_private_ip" {
  value       = azurerm_network_interface.core_vm.private_ip_address
  description = "Private IP address of CoreServicesVM."
}

output "manufacturing_vm_private_ip" {
  value       = azurerm_network_interface.manufacturing_vm.private_ip_address
  description = "Private IP address of ManufacturingVM."
}
