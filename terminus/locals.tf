locals {
  resource_group_name = "rg_${var.project_name}_${var.environment}_${var.location_short}"
  tenant_id           = var.tenant_id

  location = var.location

  vnet_name        = "${var.vnet_name}-${var.project_name}-${var.environment}-${var.location_short}"
  address_space    = var.address_space
  nat_gateway_name = "${var.nat_gateway_name}-${var.project_name}-${var.environment}-${var.location_short}"
  subnets          = var.subnets

  log_analytics_workspace_name    = "${var.log_analytics_workspace_name}-${var.project_name}-${var.environment}-${var.location_short}"
  log_analytics_retention_in_days = var.log_analytics_retention_in_days
  log_analytics_sku               = var.log_analytics_sku

  vault_name = "kv-${substr(var.subscription_id, 0, 8)}-${var.environment}-${var.location_short}"

  storage_account_name = "st${var.project_name}${var.environment}${var.location_short}"

  container_registry_name                          = "cr${var.project_name}${var.environment}${replace(var.location_short, "-", "")}"
  container_registry_sku                           = var.container_registry_sku
  container_registry_admin_enabled                 = var.container_registry_admin_enabled
  container_registry_public_network_access_enabled = var.container_registry_public_network_access_enabled

  tags = {
    Environment = var.environment
    Project     = var.project_name
    Location    = var.location
    Owner       = var.owner
    ManagedBy   = var.managed_by
  }
}
