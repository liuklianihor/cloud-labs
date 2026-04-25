variable "tenant_id" {
  type        = string
  description = "Azure tenant ID used by the AzureRM provider."
}

variable "subscription_id" {
  type        = string
  description = "Subscription ID used by Terraform to authenticate to Azure."
}

variable "management_group_id" {
  type        = string
  description = "Unique management group ID."
  default     = "az104-mg1"
}

variable "management_group_display_name" {
  type        = string
  description = "Management group display name."
  default     = "az104-mg1"
}

variable "helpdesk_group_display_name" {
  type        = string
  description = "Microsoft Entra security group that receives the role assignments."
  default     = "helpdesk"
}

variable "helpdesk_group_description" {
  type        = string
  description = "Description for the helpdesk group."
  default     = "Help Desk group for Azure RBAC assignments."
}

variable "custom_support_request_role_name" {
  type        = string
  description = "Name of the custom Azure RBAC role."
  default     = "Custom Support Request"
}

variable "custom_support_request_role_description" {
  type        = string
  description = "Description of the custom Azure RBAC role."
  default     = "A custom contributor role for support requests."
}
