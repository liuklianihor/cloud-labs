data "azurerm_client_config" "current" {}

resource "random_string" "storage_suffix" {
  length  = 6
  upper   = false
  numeric = true
  special = false
}

locals {
  storage_account_name = substr(lower("${var.storage_account_prefix}${random_string.storage_suffix.result}"), 0, 24)

  common_tags = merge(var.tags, {
    managed_by = "terraform"
    lab        = "az104-lab10"
  })
}

resource "azurerm_resource_group" "region1" {
  name     = var.resource_group_region1_name
  location = var.location_region1
  tags     = local.common_tags
}

resource "azurerm_resource_group" "region2" {
  name     = var.resource_group_region2_name
  location = var.location_region2
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "region1" {
  name                = "${var.vm_name}-vnet"
  location            = azurerm_resource_group.region1.location
  resource_group_name = azurerm_resource_group.region1.name
  address_space       = var.address_space_region1
  tags                = local.common_tags
}

resource "azurerm_subnet" "region1" {
  name                 = "${var.vm_name}-subnet"
  resource_group_name  = azurerm_resource_group.region1.name
  virtual_network_name = azurerm_virtual_network.region1.name
  address_prefixes     = var.subnet_prefix_region1
}

resource "azurerm_network_security_group" "region1" {
  name                = "${var.vm_name}-nsg"
  location            = azurerm_resource_group.region1.location
  resource_group_name = azurerm_resource_group.region1.name
  tags                = local.common_tags

  security_rule {
    name                       = "AllowRDP"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "region1" {
  subnet_id                 = azurerm_subnet.region1.id
  network_security_group_id = azurerm_network_security_group.region1.id
}

resource "azurerm_public_ip" "vm" {
  name                = "${var.vm_name}-pip"
  location            = azurerm_resource_group.region1.location
  resource_group_name = azurerm_resource_group.region1.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_network_interface" "vm" {
  name                = "${var.vm_name}-nic"
  location            = azurerm_resource_group.region1.location
  resource_group_name = azurerm_resource_group.region1.name
  tags                = local.common_tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.region1.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm.id
  }
}

resource "azurerm_windows_virtual_machine" "vm" {
  name                = var.vm_name
  location            = azurerm_resource_group.region1.location
  resource_group_name = azurerm_resource_group.region1.name
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [
    azurerm_network_interface.vm.id,
  ]
  computer_name       = var.vm_name
  provision_vm_agent  = true
  patch_mode          = "AutomaticByOS"
  tags                = local.common_tags

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = "${var.vm_name}-osdisk"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }

  boot_diagnostics {}
}

resource "azurerm_virtual_network" "region2" {
  name                = "${var.vm_name}-dr-vnet"
  location            = azurerm_resource_group.region2.location
  resource_group_name = azurerm_resource_group.region2.name
  address_space       = var.address_space_region2
  tags                = local.common_tags
}

resource "azurerm_subnet" "region2" {
  name                 = "${var.vm_name}-dr-subnet"
  resource_group_name  = azurerm_resource_group.region2.name
  virtual_network_name = azurerm_virtual_network.region2.name
  address_prefixes     = var.subnet_prefix_region2
}

resource "azurerm_public_ip" "dr_vm" {
  name                = "${var.vm_name}-dr-pip"
  location            = azurerm_resource_group.region2.location
  resource_group_name = azurerm_resource_group.region2.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_storage_account" "cache_and_diagnostics" {
  name                     = local.storage_account_name
  location                 = azurerm_resource_group.region1.location
  resource_group_name      = azurerm_resource_group.region1.name
  account_tier             = "Standard"
  account_replication_type  = "LRS"
  account_kind             = "StorageV2"
  min_tls_version          = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                     = local.common_tags
}

resource "azurerm_recovery_services_vault" "region1" {
  name                = var.vault_region1_name
  location            = azurerm_resource_group.region1.location
  resource_group_name = azurerm_resource_group.region1.name
  sku                 = "Standard"
  storage_mode_type   = "GeoRedundant"
  public_network_access_enabled = true
  tags                = local.common_tags
}

resource "azurerm_backup_policy_vm" "region1" {
  name                            = "az104-backup"
  resource_group_name             = azurerm_resource_group.region1.name
  recovery_vault_name             = azurerm_recovery_services_vault.region1.name
  timezone                        = var.time_zone
  policy_type                     = "V1"
  instant_restore_retention_days  = 2

  backup {
    frequency = "Daily"
    time      = "00:00"
  }

  retention_daily {
    count = 7
  }
}

resource "azurerm_backup_protected_vm" "region1" {
  resource_group_name = azurerm_resource_group.region1.name
  recovery_vault_name = azurerm_recovery_services_vault.region1.name
  source_vm_id        = azurerm_windows_virtual_machine.vm.id
  backup_policy_id    = azurerm_backup_policy_vm.region1.id

  depends_on = [
    azurerm_backup_policy_vm.region1,
    azurerm_windows_virtual_machine.vm,
  ]
}

resource "azurerm_monitor_diagnostic_setting" "region1" {
  name                       = "LogsAndMetricsToStorage"
  target_resource_id         = azurerm_recovery_services_vault.region1.id
  storage_account_id         = azurerm_storage_account.cache_and_diagnostics.id
  enabled_log {
    category = "AzureBackupReport"
  }
  enabled_log {
    category = "AddonAzureBackupJobs"
  }
  enabled_log {
    category = "AddonAzureBackupAlerts"
  }
  enabled_log {
    category = "AzureSiteRecoveryJobs"
  }
  enabled_log {
    category = "AzureSiteRecoveryEvents"
  }
  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_recovery_services_vault" "region2" {
  name                = var.vault_region2_name
  location            = azurerm_resource_group.region2.location
  resource_group_name = azurerm_resource_group.region2.name
  sku                 = "Standard"
  storage_mode_type   = "GeoRedundant"
  public_network_access_enabled = true
  tags                = local.common_tags
}

output "primary_resource_group_name" {
  value       = azurerm_resource_group.region1.name
  description = "Primary resource group."
}

output "secondary_resource_group_name" {
  value       = azurerm_resource_group.region2.name
  description = "Secondary resource group."
}

output "primary_vault_name" {
  value       = azurerm_recovery_services_vault.region1.name
  description = "Recovery Services vault used for backup."
}

output "secondary_vault_name" {
  value       = azurerm_recovery_services_vault.region2.name
  description = "Recovery Services vault used for replication."
}

output "vm_public_ip" {
  value       = azurerm_public_ip.vm.ip_address
  description = "Public IP address of the primary VM."
}

output "storage_account_name" {
  value       = azurerm_storage_account.cache_and_diagnostics.name
  description = "Storage account used for diagnostics and ASR staging cache."
}
