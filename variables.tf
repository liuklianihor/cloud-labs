variable "tenant_id" {
  type        = string
  description = "Azure tenant ID used by the AzureRM provider."
}

variable "subscription_id" {
  type        = string
  description = "Azure subscription ID used by the AzureRM provider."
}

variable "location" {
  type        = string
  description = "Azure region."
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group."
  default     = "az104-rg5"
}

variable "admin_username" {
  type        = string
  description = "Local admin user name for the Windows VMs."
  default     = "localadmin"
}

variable "admin_password" {
  type        = string
  description = "Local admin password for the Windows VMs."
  sensitive   = true
  default     = "ChangeMe!123456789"
}
