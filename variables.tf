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
  description = "Azure region.."
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the shared resource group."
  default     = "az104-rg4"
}

variable "core_vnet_name" {
  type        = string
  description = "Name of the Core Services virtual network."
  default     = "CoreServicesVnet"
}

variable "manufacturing_vnet_name" {
  type        = string
  description = "Name of the Manufacturing virtual network."
  default     = "ManufacturingVnet"
}

variable "public_dns_zone_name" {
  type    = string
  default = "contoso-lab-liuklian.com"
}

variable "private_dns_zone_name" {
  type        = string
  description = "Private Azure DNS zone name."
  default     = "private.contoso.com"
}

variable "sensor_vm_ip" {
  type        = string
  description = "IP address used in the DNS A records."
  default     = "10.1.1.4"
}
