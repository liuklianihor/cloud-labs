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
  description = "Azure region for all resources."
  default     = "East US"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group."
  default     = "az104-rg11"
}

variable "vm_name" {
  type        = string
  description = "Virtual machine name."
  default     = "az104-vm0"
}

variable "vm_size" {
  type        = string
  description = "Virtual machine size."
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

variable "alert_email" {
  type        = string
  description = "Email address that receives Azure Monitor notifications."
}

variable "time_zone" {
  type        = string
  description = "Local time zone name used by the alert processing rule."
  default     = "UTC"
}

variable "address_space" {
  type        = list(string)
  description = "Virtual network address space."
  default     = ["10.11.0.0/16"]
}

variable "subnet_prefixes" {
  type        = list(string)
  description = "Subnet prefix for the virtual machine."
  default     = ["10.11.1.0/24"]
}

variable "log_analytics_retention_days" {
  type        = number
  description = "Retention for the Log Analytics workspace."
  default     = 30
}

variable "tags" {
  type        = map(string)
  description = "Common tags to apply to resources."
  default = {
    lab       = "az104-lab11"
    managed_by = "terraform"
  }
}
