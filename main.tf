locals {
  core_services_vnet = {
    name          = var.core_vnet_name
    address_space = ["10.20.0.0/16"]
    subnets = {
      shared_services = {
        name             = "SharedServicesSubnet"
        address_prefixes = ["10.20.10.0/24"]
      }
      database = {
        name             = "DatabaseSubnet"
        address_prefixes = ["10.20.20.0/24"]
      }
    }
  }

  manufacturing_vnet = {
    name          = var.manufacturing_vnet_name
    address_space = ["10.30.0.0/16"]
    subnets = {
      sensor_1 = {
        name             = "SensorSubnet1"
        address_prefixes = ["10.30.20.0/24"]
      }
      sensor_2 = {
        name             = "SensorSubnet2"
        address_prefixes = ["10.30.21.0/24"]
      }
    }
  }
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
}

#
resource "azurerm_virtual_network" "core_services" {
  name                = local.core_services_vnet.name
  location            = azurerm_resource_group.lab.location
  resource_group_name  = azurerm_resource_group.lab.name
  address_space       = local.core_services_vnet.address_space
}

resource "azurerm_subnet" "core_shared_services" {
  name                 = local.core_services_vnet.subnets.shared_services.name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.core_services.name
  address_prefixes     = local.core_services_vnet.subnets.shared_services.address_prefixes
}

resource "azurerm_subnet" "core_database" {
  name                 = local.core_services_vnet.subnets.database.name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.core_services.name
  address_prefixes     = local.core_services_vnet.subnets.database.address_prefixes
}

#
resource "azurerm_virtual_network" "manufacturing" {
  name                = local.manufacturing_vnet.name
  location            = azurerm_resource_group.lab.location
  resource_group_name  = azurerm_resource_group.lab.name
  address_space       = local.manufacturing_vnet.address_space
}

resource "azurerm_subnet" "manufacturing_sensor_1" {
  name                 = local.manufacturing_vnet.subnets.sensor_1.name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.manufacturing.name
  address_prefixes     = local.manufacturing_vnet.subnets.sensor_1.address_prefixes
}

resource "azurerm_subnet" "manufacturing_sensor_2" {
  name                 = local.manufacturing_vnet.subnets.sensor_2.name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.manufacturing.name
  address_prefixes     = local.manufacturing_vnet.subnets.sensor_2.address_prefixes
}

#
resource "azurerm_application_security_group" "asg_web" {
  name                = "asg-web"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}

resource "azurerm_network_security_group" "secure" {
  name                = "myNSGSecure"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
}

resource "azurerm_network_security_rule" "allow_asg" {
  name                        = "AllowASG"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_ranges     = ["80", "443"]
  source_application_security_group_ids = [azurerm_application_security_group.asg_web.id]
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name  = azurerm_network_security_group.secure.name
}

resource "azurerm_network_security_rule" "deny_internet_outbound" {
  name                        = "DenyInternetOutbound"
  priority                    = 4096
  direction                   = "Outbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "Internet"
  resource_group_name         = azurerm_resource_group.lab.name
  network_security_group_name = azurerm_network_security_group.secure.name
}

resource "azurerm_subnet_network_security_group_association" "core_shared_services" {
  subnet_id                 = azurerm_subnet.core_shared_services.id
  network_security_group_id = azurerm_network_security_group.secure.id
}

#
resource "azurerm_dns_zone" "public" {
  name                = var.public_dns_zone_name
  resource_group_name = azurerm_resource_group.lab.name
}

resource "azurerm_dns_a_record" "www" {
  name                = "www"
  zone_name           = azurerm_dns_zone.public.name
  resource_group_name = azurerm_resource_group.lab.name
  ttl                 = 1
  records             = [var.sensor_vm_ip]
}

resource "azurerm_private_dns_zone" "private" {
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.lab.name
}

resource "azurerm_private_dns_zone_virtual_network_link" "manufacturing_link" {
  name                  = "manufacturing-link"
  resource_group_name    = azurerm_resource_group.lab.name
  private_dns_zone_name  = azurerm_private_dns_zone.private.name
  virtual_network_id     = azurerm_virtual_network.manufacturing.id
}

resource "azurerm_private_dns_a_record" "sensorvm" {
  name                = "sensorvm"
  zone_name           = azurerm_private_dns_zone.private.name
  resource_group_name = azurerm_resource_group.lab.name
  ttl                 = 1
  records             = [var.sensor_vm_ip]
}

output "core_services_vnet" {
  value       = azurerm_virtual_network.core_services.name
  description = "Task 1: CoreServicesVnet created in Terraform."
}

output "manufacturing_vnet" {
  value       = azurerm_virtual_network.manufacturing.name
  description = "Task 2: ManufacturingVnet created in Terraform."
}

output "asg_name" {
  value       = azurerm_application_security_group.asg_web.name
  description = "Task 3: Application Security Group name."
}

output "nsg_name" {
  value       = azurerm_network_security_group.secure.name
  description = "Task 3: Network Security Group name."
}

output "public_dns_zone" {
  value       = azurerm_dns_zone.public.name
  description = "Task 4: Public DNS zone."
}

output "private_dns_zone" {
  value       = azurerm_private_dns_zone.private.name
  description = "Task 4: Private DNS zone."
}
