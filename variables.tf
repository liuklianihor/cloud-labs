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
  description = "Azure region for the resource group, Container Apps environment, and container app."
  default     = "eastus"
}

variable "container_app_environment_name" {
  type        = string
  description = "Azure Container Apps environment name."
  default     = "my-environment"
}

variable "container_app_name" {
  type        = string
  description = "Azure Container App name."
  default     = "my-app"
}

variable "log_analytics_workspace_name" {
  type        = string
  description = "Log Analytics workspace name for the Container Apps environment."
  default     = "my-environment-law"
}

variable "container_image" {
  type        = string
  description = "Public quickstart image used by the Container App."
  default     = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}

variable "container_port" {
  type        = number
  description = "Port exposed by the container app."
  default     = 80
}

variable "cpu_cores" {
  type        = number
  description = "CPU cores allocated to the container."
  default     = 0.25
}

variable "memory_in_gb" {
  type        = string
  description = "Memory allocated to the container."
  default     = "0.5Gi"
}
