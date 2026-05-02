resource "azurerm_resource_group" "rg9" {
  name     = var.resource_group_name
  location = var.resource_group_location
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_container_group" "aci" {
  name                = var.container_name
  location            = azurerm_resource_group.rg9.location
  resource_group_name = azurerm_resource_group.rg9.name
  ip_address_type     = "Public"
  dns_name_label      = "${var.dns_name_label_prefix}-${random_string.suffix.result}"
  os_type             = "Linux"
  restart_policy      = "Always"

  container {
    name   = var.container_name
    image  = var.container_image
    cpu    = var.cpu_cores
    memory = var.memory_in_gb

    ports {
      port     = var.container_port
      protocol = "TCP"
    }
  }
}

output "container_fqdn" {
  value       = azurerm_container_group.aci.fqdn
  description = "Public FQDN of the Azure Container Instance."
}

output "container_ip_address" {
  value       = azurerm_container_group.aci.ip_address
  description = "Public IP address of the Azure Container Instance."
}
