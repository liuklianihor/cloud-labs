locals {
  resource_tags = {
    (var.cost_center_tag_name) = var.cost_center_tag_value
  }
}

#
resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.resource_tags
}

#
data "azurerm_policy_definition" "require_tag_and_value" {
  display_name = "Require a tag and its value on resources"
}

resource "azurerm_resource_group_policy_assignment" "require_cost_center" {
  name                 = "require-cost-center-tag-and-value"
  display_name         = "Require Cost Center tag and its value on resources"
  resource_group_id    = azurerm_resource_group.lab.id
  policy_definition_id = data.azurerm_policy_definition.require_tag_and_value.id
  enforce              = true

  parameters = jsonencode({
    tagName = {
      value = var.cost_center_tag_name
    }
    tagValue = {
      value = var.cost_center_tag_value
    }
  })
}

#
data "azurerm_policy_definition" "inherit_tag_if_missing" {
  display_name = "Inherit a tag from the resource group if missing"
}

resource "azurerm_resource_group_policy_assignment" "inherit_cost_center" {
  name                 = "inherit-cost-center-tag-if-missing"
  display_name         = "Inherit the Cost Center tag and its value 000 from the resource group if missing"
  description          = "Inherit the Cost Center tag and its value 000 from the resource group if missing"
  resource_group_id    = azurerm_resource_group.lab.id
  policy_definition_id = data.azurerm_policy_definition.inherit_tag_if_missing.id
  enforce              = true
  location             = var.location

  identity {
    type = "SystemAssigned"
  }

  parameters = jsonencode({
    tagName = {
      value = var.cost_center_tag_name
    }
  })
}

resource "azurerm_resource_group_policy_remediation" "inherit_cost_center" {
  name                = "remediate-inherit-cost-center-tag"
  resource_group_id   = azurerm_resource_group.lab.id
  policy_assignment_id = azurerm_resource_group_policy_assignment.inherit_cost_center.id
}

#
resource "azurerm_management_lock" "rg_lock" {
  name       = "rg-lock"
  scope      = azurerm_resource_group.lab.id
  lock_level = "CanNotDelete"
  notes      = "Protect az104-rg2 from accidental deletion."
}

output "resource_group_id" {
  value       = azurerm_resource_group.lab.id
  description = "The lab resource group ID."
}

output "require_policy_assignment_id" {
  value       = azurerm_resource_group_policy_assignment.require_cost_center.id
  description = "ID of the deny policy assignment."
}

output "inherit_policy_assignment_id" {
  value       = azurerm_resource_group_policy_assignment.inherit_cost_center.id
  description = "ID of the modify policy assignment."
}

output "resource_lock_id" {
  value       = azurerm_management_lock.rg_lock.id
  description = "ID of the resource group lock."
}
