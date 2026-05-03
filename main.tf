data "azurerm_client_config" "current" {}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  lower   = true
  numeric = true
  special = false
}

locals {
  name_prefix = "az104-lab11"
  common_tags  = var.tags
  rg_name      = var.resource_group_name
}

resource "azurerm_resource_group" "this" {
  name     = local.rg_name
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "this" {
  name                = "${var.vm_name}-vnet"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = var.address_space
  tags                = local.common_tags
}

resource "azurerm_subnet" "this" {
  name                 = "${var.vm_name}-subnet"
  resource_group_name   = azurerm_resource_group.this.name
  virtual_network_name  = azurerm_virtual_network.this.name
  address_prefixes      = var.subnet_prefixes
}

resource "azurerm_network_security_group" "this" {
  name                = "${var.vm_name}-nsg"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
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

resource "azurerm_subnet_network_security_group_association" "this" {
  subnet_id                 = azurerm_subnet.this.id
  network_security_group_id  = azurerm_network_security_group.this.id
}

resource "azurerm_public_ip" "this" {
  name                = "${var.vm_name}-pip"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_network_interface" "this" {
  name                = "${var.vm_name}-nic"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.common_tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.this.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.this.id
  }
}

resource "azurerm_windows_virtual_machine" "this" {
  name                = var.vm_name
  computer_name       = var.vm_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  size                = var.vm_size
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  network_interface_ids = [
    azurerm_network_interface.this.id
  ]

  provision_vm_agent = true
  patch_mode         = "AutomaticByOS"
  tags               = local.common_tags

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

resource "azurerm_log_analytics_workspace" "this" {
  name                = "${local.name_prefix}-${random_string.suffix.result}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days    = var.log_analytics_retention_days
  tags                = local.common_tags
}

resource "azurerm_monitor_data_collection_rule" "vm_insights" {
  name                = "${local.name_prefix}-dcr"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  kind                = "Windows"
  tags                = local.common_tags

  destinations {
    log_analytics {
      name                 = "la"
      workspace_resource_id = azurerm_log_analytics_workspace.this.id
    }
  }

  data_sources {
    performance_counter {
      name                          = "vmPerformance"
      streams                       = ["Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor(_Total)\\% Processor Time",
        "\\Memory\\Available MBytes",
      ]
    }
  }

  data_flow {
    streams      = ["Microsoft-InsightsMetrics"]
    destinations = ["la"]
  }
}

resource "azurerm_virtual_machine_extension" "azure_monitor_agent" {
  name                 = "AzureMonitorWindowsAgent"
  virtual_machine_id   = azurerm_windows_virtual_machine.this.id
  publisher            = "Microsoft.Azure.Monitor"
  type                 = "AzureMonitorWindowsAgent"
  type_handler_version = "1.0"
  auto_upgrade_minor_version = true
}

resource "azurerm_monitor_data_collection_rule_association" "vm" {
  name                    = "${var.vm_name}-dcr-association"
  target_resource_id      = azurerm_windows_virtual_machine.this.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.vm_insights.id
}

resource "azurerm_monitor_action_group" "ops" {
  name                = "alert-the-operations-team"
  resource_group_name = azurerm_resource_group.this.name
  short_name          = "AlertOpsTeam"
  tags                = local.common_tags

  email_receiver {
    name                    = "VM was deleted"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_activity_log_alert" "vm_deleted" {
  name                = "VM-was-deleted"
  resource_group_name = azurerm_resource_group.this.name
  location            = "global"
  scopes              = ["/subscriptions/${var.subscription_id}"]
  description         = "A VM in the subscription was deleted."
  enabled             = true
  tags                = local.common_tags

  criteria {
    category       = "Administrative"
    operation_name = "Microsoft.Compute/virtualMachines/delete"
  }

  action {
    action_group_id = azurerm_monitor_action_group.ops.id
  }
}

resource "azurerm_monitor_alert_processing_rule_suppression" "planned_maintenance" {
  name                = "PlannedMaintenance"
  resource_group_name = azurerm_resource_group.this.name
  scopes              = ["/subscriptions/${var.subscription_id}"]
  description         = "Suppress notifications during planned maintenance."
  enabled             = true
  tags                = local.common_tags

  schedule {
    time_zone = var.time_zone

    recurrence {
      daily {
        start_time = "22:00:00"
        end_time   = "07:00:00"
      }
    }
  }
}

output "resource_group_name" {
  description = "Resource group."
  value       = azurerm_resource_group.this.name
}

output "vm_name" {
  description = "Windows virtual machine name."
  value       = azurerm_windows_virtual_machine.this.name
}

output "vm_public_ip" {
  description = "Public IP address assigned to the VM."
  value       = azurerm_public_ip.this.ip_address
}

output "log_analytics_workspace_name" {
  description = "Log Analytics workspace name."
  value       = azurerm_log_analytics_workspace.this.name
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID."
  value       = azurerm_log_analytics_workspace.this.id
}

output "action_group_name" {
  description = "Monitor action group name."
  value       = azurerm_monitor_action_group.ops.name
}

output "alert_rule_name" {
  description = "Alert rule name."
  value       = azurerm_monitor_activity_log_alert.vm_deleted.name
}

output "processing_rule_name" {
  description = "Alert processing rule name."
  value       = azurerm_monitor_alert_processing_rule_suppression.planned_maintenance.name
}

output "kql_query" {
  description = "Query."
  value = <<-EOT
InsightsMetrics
| where TimeGenerated > ago(1h)
| where Name == "UtilizationPercentage"
| summarize avg(Val) by bin(TimeGenerated, 5m), Computer
| render timechart
EOT
}
