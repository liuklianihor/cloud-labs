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
  default     = "East US"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group."
  default     = "az104-rg7"
}

variable "storage_account_prefix" {
  type        = string
  description = "Prefix for the globally unique storage account name."
  default     = "stlab6"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space."
  default     = ["10.70.0.0/16"]
}

variable "subnet_address_prefix" {
  type        = list(string)
  description = "Address prefix for the storage subnet."
  default     = ["10.70.1.0/24"]
}
