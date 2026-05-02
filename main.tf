resource "azurerm_resource_group" "rg9" {
  name     = var.resource_group_name
  location = var.resource_group_location
}

resource "azurerm_log_analytics_workspace" "aca" {
  name                = var.log_analytics_workspace_name
  location            = azurerm_resource_group.rg9.location
  resource_group_name = azurerm_resource_group.rg9.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_container_app_environment" "aca" {
  name                       = var.container_app_environment_name
  location                   = azurerm_resource_group.rg9.location
  resource_group_name        = azurerm_resource_group.rg9.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.aca.id
}

resource "azurerm_container_app" "my_app" {
  name                         = var.container_app_name
  resource_group_name          = azurerm_resource_group.rg9.name
  container_app_environment_id = azurerm_container_app_environment.aca.id
  revision_mode                = "Single"

  ingress {
    external_enabled = true
    target_port      = var.container_port
    transport        = "auto"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  template {
    container {
      name   = var.container_app_name
      image  = var.container_image
      cpu    = var.cpu_cores
      memory = var.memory_in_gb
    }

    min_replicas = 1
    max_replicas = 1
  }
}

output "resource_group_name" {
  value       = azurerm_resource_group.rg9.name
  description = "Resource group that contains the Azure Container Apps resources."
}

output "container_app_environment_name" {
  value       = azurerm_container_app_environment.aca.name
  description = "Azure Container Apps environment name."
}

output "container_app_url" {
  value       = azurerm_container_app.my_app.ingress[0].fqdn
  description = "Public URL of the Azure Container App."
}
