variable "tenant_id" {
  type        = string
  description = "Azure tenant ID used by the AzureRM provider."
}

variable "subscription_id" {
  type        = string
  description = "Azure subscription ID used by the AzureRM provider."
}

variable "location_region1" {
  type        = string
  description = "Primary Azure region."
  default     = "East US"
}

variable "location_region2" {
  type        = string
  description = "Secondary Azure region for disaster recovery."
  default     = "West US"
}

variable "resource_group_region1_name" {
  type        = string
  description = "Primary resource group name."
  default     = "az104-rg-region1"
}

variable "resource_group_region2_name" {
  type        = string
  description = "Secondary resource group name."
  default     = "az104-rg-region2"
}

variable "vault_region1_name" {
  type        = string
  description = "Recovery Services vault name in the primary region."
  default     = "az104-rsv-region1"
}

variable "vault_region2_name" {
  type        = string
  description = "Recovery Services vault name in the secondary region."
  default     = "az104-rsv-region2"
}

variable "vm_name" {
  type        = string
  description = "Primary virtual machine name."
  default     = "az104-10-vm0"
}

variable "vm_size" {
  type        = string
  description = "Size for the primary virtual machine."
  default     = "Standard_D2s_v3"
}

variable "admin_username" {
  type        = string
  description = "Local administrator username for the VM."
  default     = "localadmin"
}

variable "admin_password" {
  type        = string
  description = "Local administrator password for the VM."
  sensitive   = true
}

variable "time_zone" {
  type        = string
  description = "Azure time zone name used for the backup policy."
  default     = "UTC"
}

variable "address_space_region1" {
  type        = list(string)
  description = "Address space for the primary virtual network."
  default     = ["10.10.0.0/16"]
}

variable "subnet_prefix_region1" {
  type        = list(string)
  description = "Subnet prefix for the primary virtual network."
  default     = ["10.10.1.0/24"]
}

variable "address_space_region2" {
  type        = list(string)
  description = "Address space for the secondary virtual network."
  default     = ["10.20.0.0/16"]
}

variable "subnet_prefix_region2" {
  type        = list(string)
  description = "Subnet prefix for the secondary virtual network."
  default     = ["10.20.1.0/24"]
}

variable "storage_account_prefix" {
  type        = string
  description = "Prefix used to generate the globally unique storage account name."
  default     = "az104lab"
}

variable "tags" {
  type        = map(string)
  description = "Optional tags applied to supported resources."
  default     = {
    lab = "az104-lab10"
  }
}
