resource "azurerm_management_group" "az104" {
  name         = "az104-mg1"
  display_name = "az104-mg1"

  timeouts {
    create = "30m"
    delete = "30m"
  }
}

resource "msgraph_resource" "helpdesk_group" {
  url = "groups"

  body = {
    displayName     = "helpdesk"
    description     = "Help Desk group for Azure RBAC assignments."
    mailEnabled     = false
    mailNickname    = replace(lower("helpdesk"), " ", "-")
    securityEnabled = true
  }
}

resource "azurerm_role_assignment" "vm_contributor" {
  scope                = azurerm_management_group.az104.id
  role_definition_name = "Virtual Machine Contributor"
  principal_id         = msgraph_resource.helpdesk_group.id

  depends_on = [
    azurerm_management_group.az104,
    msgraph_resource.helpdesk_group,
  ]
}

resource "azurerm_role_definition" "custom_support_request" {
  name        = "Custom Support Request"
  scope       = azurerm_management_group.az104.id
  description = "A custom contributor role for support requests."

  permissions {
    actions = [
      "Microsoft.Authorization/*/read",
      "Microsoft.Resources/subscriptions/resourceGroups/read",
      "Microsoft.Support/*",
    ]

    not_actions = [
      "Microsoft.Support/register/action",
    ]
  }

  assignable_scopes = [
    azurerm_management_group.az104.id,
  ]
}

resource "azurerm_role_assignment" "custom_support_request" {
  scope              = azurerm_management_group.az104.id
  role_definition_id = azurerm_role_definition.custom_support_request.role_definition_resource_id
  principal_id       = msgraph_resource.helpdesk_group.id

  depends_on = [
    azurerm_role_definition.custom_support_request,
    msgraph_resource.helpdesk_group,
  ]
}

output "management_group_id" {
  value       = azurerm_management_group.az104.id
  description = "Created management group scope."
}

output "helpdesk_group_object_id" {
  value       = msgraph_resource.helpdesk_group.id
  description = "Object ID of the created Help Desk group."
}

output "custom_support_request_role_id" {
  value       = azurerm_role_definition.custom_support_request.role_definition_resource_id
  description = "Resource ID of the custom RBAC role."
}
