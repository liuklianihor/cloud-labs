locals {
  disks = {
    disk1 = {
      name = "az104-disk1"
      sku  = "Standard_LRS"
    }
    disk2 = {
      name = "az104-disk2"
      sku  = "Standard_LRS"
    }
    disk3 = {
      name = "az104-disk3"
      sku  = "Standard_LRS"
    }
    disk4 = {
      name = "az104-disk4"
      sku  = "Standard_LRS"
    }
    disk5 = {
      name = "az104-disk5"
      sku  = "StandardSSD_LRS"
    }
  }
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_managed_disk" "lab" {
  for_each = local.disks

  name                 = each.value.name
  location             = azurerm_resource_group.lab.location
  resource_group_name   = azurerm_resource_group.lab.name
  storage_account_type  = each.value.sku
  create_option        = "Empty"
  disk_size_gb         = var.disk_size_gb
}

output "resource_group_name" {
  value       = azurerm_resource_group.lab.name
  description = "Name of the lab resource group."
}

output "managed_disks" {
  value       = { for k, d in azurerm_managed_disk.lab : k => d.name }
  description = "Managed disk names created by Terraform."
}
