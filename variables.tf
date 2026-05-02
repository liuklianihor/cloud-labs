variable "tenant_id" {
  type        = string
  description = "Azure tenant ID used by the AzureRM provider."
}

variable "subscription_id" {
  type        = string
  description = "Azure subscription ID used by the AzureRM provider."
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name."
  default     = "az104-rg9"
}
