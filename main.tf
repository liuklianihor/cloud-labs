resource "azurerm_resource_group" "rg9" {
  name     = var.resource_group_name
  location = "swedencentral"
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_service_plan" "plan" {
  name                = "appplan-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.rg9.name
  location            = azurerm_resource_group.rg9.location
  os_type             = "Linux"
  sku_name            = "S1"
}

resource "azurerm_linux_web_app" "webapp" {
  name                = "webapp-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.rg9.name
  location            = azurerm_service_plan.plan.location
  service_plan_id     = azurerm_service_plan.plan.id

  site_config {
    application_stack {
      php_version = "8.2"
    }
  }
}

resource "azurerm_linux_web_app_slot" "staging" {
  name           = "staging"
  app_service_id = azurerm_linux_web_app.webapp.id

  site_config {
    application_stack {
      php_version = "8.2"
    }
  }
}

resource "azurerm_app_service_source_control_slot" "sourcecontrol" {
  slot_id                = azurerm_linux_web_app_slot.staging.id
  repo_url               = "https://github.com/Azure-Samples/php-docs-hello-world"
  branch                 = "master"
  use_manual_integration = true
  use_mercurial          = false
}

output "lab09a_webapp_staging_url" {
  value = "https://${azurerm_linux_web_app_slot.staging.default_hostname}"
}
