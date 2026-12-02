variable "project_name" {
  type = string
}

variable "subscription_id" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "environment" {
  type = string
}


variable "location" {
  type = string
}

variable "location_short" {
  type = string
}

variable "owner" {
  type = string
}

variable "managed_by" {
  type = string
}

variable "vnet_name" {
  type = string
}

variable "address_space" {
  type = string
}

variable "nat_gateway_name" {
  type = string
}

variable "subnets" {
  type = map(object({
    prefix      = string
    nat_gateway = optional(bool, false)
  }))
}

variable "log_analytics_workspace_name" {
  type = string
}

variable "log_analytics_retention_in_days" {
  type = number
}

variable "log_analytics_sku" {
  type = string
}

variable "container_registry_sku" {
  type = string
}

variable "container_registry_admin_enabled" {
  type = bool
}

variable "container_registry_public_network_access_enabled" {
  type = bool
}