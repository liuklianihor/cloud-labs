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
  description = "Azure region for the lab resources."
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the lab resource group."
  default     = "az104-rg3"
}

variable "disk_size_gb" {
  type        = number
  description = "Disk size in GiB for the managed disks."
  default     = 32
}
