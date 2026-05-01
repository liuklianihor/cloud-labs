resource "random_string" "storage_suffix" {
  length  = 8
  upper   = false
  lower   = true
  numeric = true
  special = false
}

locals {
  storage_account_name = substr("${var.storage_account_prefix}${random_string.storage_suffix.result}", 0, 24)
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "vnet1" {
  name                = "vnet1"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "default" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.vnet1.name
  address_prefixes     = var.subnet_address_prefix

  service_endpoints = [
    "Microsoft.Storage",
  ]
}

resource "azurerm_storage_account" "lab" {
  name                     = local.storage_account_name
  resource_group_name      = azurerm_resource_group.lab.name
  location                 = azurerm_resource_group.lab.location
  account_tier             = "Standard"
  account_replication_type  = "RAGRS"
  account_kind             = "StorageV2"
  min_tls_version          = "TLS1_2"
  public_network_access_enabled = true

  allow_nested_items_to_be_public = false

  tags = {
    lab = "az104-lab7"
  }
}

resource "azurerm_storage_container" "data" {
  name                 = "data"
  storage_account_id   = azurerm_storage_account.lab.id
  container_access_type = "private"
}

resource "azurerm_storage_container_immutability_policy" "data" {
  storage_container_resource_manager_id = azurerm_storage_container.data.id
  immutability_period_in_days           = 180
}

resource "azurerm_storage_management_policy" "move_to_cool" {
  storage_account_id = azurerm_storage_account.lab.id

  rule {
    name    = "Movetocool"
    enabled = true

    filters {
      blob_types = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 30
      }
    }
  }
}

resource "azurerm_storage_share" "share1" {
  name               = "share1"
  storage_account_id = azurerm_storage_account.lab.id
  quota             = 50
  access_tier       = "TransactionOptimized"
}

resource "azurerm_storage_account_network_rules" "lab" {
  storage_account_id = azurerm_storage_account.lab.id

  default_action             = "Deny"
  bypass                     = ["AzureServices"]
  virtual_network_subnet_ids = [azurerm_subnet.default.id]

  depends_on = [
    azurerm_storage_container.data,
    azurerm_storage_share.share1,
    azurerm_storage_container_immutability_policy.data,
    azurerm_storage_management_policy.move_to_cool
  ]
}

output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "storage_account_name" {
  value = azurerm_storage_account.lab.name
}

output "storage_account_primary_blob_endpoint" {
  value = azurerm_storage_account.lab.primary_blob_endpoint
}

output "blob_container_name" {
  value = azurerm_storage_container.data.name
}

output "file_share_name" {
  value = azurerm_storage_share.share1.name
}

output "blob_container_url" {
  value = "https://${azurerm_storage_account.lab.name}.blob.core.windows.net/${azurerm_storage_container.data.name}"
}

output "file_share_url" {
  value = "https://${azurerm_storage_account.lab.name}.file.core.windows.net/${azurerm_storage_share.share1.name}"
}
