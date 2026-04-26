variable "tenant_id" {
  type        = string
  description = "Azure tenant ID used by the AzureRM provider."
}

variable "subscription_id" {
  type        = string
  description = "Subscription ID used by Terraform to authenticate to Azure."
}

variable "location" {
  type        = string
  description = "Azure region for the lab resources."
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the lab resource group."
  default     = "az104-rg2"
}

variable "cost_center_tag_name" {
  type        = string
  description = "Name of the cost center tag."
  default     = "Cost Center"
}

variable "cost_center_tag_value" {
  type        = string
  description = "Value of the cost center tag."
  default     = "000"
}
