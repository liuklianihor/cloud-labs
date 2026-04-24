variable "tenant_domain" {
  type        = string
  description = "Verified tenant domain, for example lyuklyanigor1806gmail.onmicrosoft.com"
}

variable "owner_object_id" {
  type        = string
  description = "Object ID of your Entra user that will own the group"
}

variable "guest_email" {
  type        = string
  description = "External guest email address"
}

variable "guest_display_name" {
  type        = string
  description = "Display name for the invited guest"
}