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

variable "resource_group_location" {
  type        = string
  description = "Azure region for the resource group and container instance."
  default     = "eastus"
}

variable "container_name" {
  type        = string
  description = "Azure Container Instance name."
  default     = "az104-c1"
}

variable "dns_name_label_prefix" {
  type        = string
  description = "Prefix for the globally unique DNS name label."
  default     = "az104-c1"
}

variable "container_image" {
  type        = string
  description = "Public container image to deploy."
  default     = "mcr.microsoft.com/azuredocs/aci-helloworld:latest"
}

variable "container_port" {
  type        = number
  description = "Port exposed by the container instance."
  default     = 80
}

variable "cpu_cores" {
  type        = number
  description = "CPU cores allocated to the container."
  default     = 1
}

variable "memory_in_gb" {
  type        = number
  description = "Memory allocated to the container in GB."
  default     = 1.5
}
