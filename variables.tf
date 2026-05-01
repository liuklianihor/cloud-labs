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
  default     = "North Europe"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group."
  default     = "az104-rg6"
}

variable "admin_username" {
  type        = string
  description = "Local admin user name for the Windows VMs."
  default     = "adminuser"
}

variable "admin_password" {
  type        = string
  description = "Local admin password for the Windows VMs."
  sensitive   = true
  default     = "ChangeMe!123456789"
}

variable "vm_size" {
  type        = string
  description = "Virtual machine size."
  default     = "Standard_D2s_v3"
}
