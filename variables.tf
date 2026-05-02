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
  default     = "swedencentral"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name."
  default     = "az104-rg8"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for the main VNet."
  default     = ["10.80.0.0/16"]
}

variable "subnet_address_prefix" {
  type        = list(string)
  description = "Address prefix for the main subnet."
  default     = ["10.80.0.0/24"]
}

variable "vm_name_prefix" {
  type        = string
  description = "Prefix for standalone VMs."
  default     = "az104-vm"
}

variable "vm_size" {
  type        = string
  description = "Standalone VM size."
  default     = "Standard_D2s_v3"
}

variable "vm1_resized_size" {
  type        = string
  description = "Final resized size for az104-vm1."
  default     = "Standard_D2as_v4"
}

variable "vmss_name" {
  type        = string
  description = "Virtual machine scale set name."
  default     = "vmss1"
}

variable "vmss_size" {
  type        = string
  description = "VMSS SKU."
  default     = "Standard_D2as_v4"
}

variable "vmss_instance_count" {
  type        = number
  description = "Initial VMSS instance count."
  default     = 2
}

variable "vmss_zones" {
  type        = list(string)
  description = "Availability zones for the VMSS."
  default     = ["1", "2", "3"]
}

variable "admin_username" {
  type        = string
  description = "Administrator username for Windows machines."
  default     = "TestUser"
}

variable "admin_password" {
  type        = string
  description = "Administrator password for Windows machines."
  sensitive   = true
  default     = "ChangeMe!123456789"
}

variable "image_publisher" {
  type        = string
  description = "Windows image publisher."
  default     = "MicrosoftWindowsServer"
}

variable "image_offer" {
  type        = string
  description = "Windows image offer."
  default     = "WindowsServer"
}

variable "image_sku" {
  type        = string
  description = "Windows image SKU."
  default     = "2022-datacenter"
}
