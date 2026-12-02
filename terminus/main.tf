module "resource_group" {
  source              = "../modules/resource-group"
  resource_group_name = local.resource_group_name
  location            = local.location
  tags                = local.tags
  environment         = var.environment
}

module "network" {
  source = "../modules/network"

  vnet_name           = local.vnet_name
  address_space       = local.address_space
  subnets             = local.subnets
  nat_gateway_name    = local.nat_gateway_name
  location            = local.location
  resource_group_name = module.resource_group.resource_group_name
  tags                = local.tags
}

module "log_analytics" {
  source = "../modules/log-analytics"

  workspace_name      = local.log_analytics_workspace_name
  location            = local.location
  resource_group_name = module.resource_group.resource_group_name
  retention_in_days   = local.log_analytics_retention_in_days
  sku                 = local.log_analytics_sku
  tags                = local.tags
}

// PASS SERVICES - requiring private endpoints
module "key_vault" {
  source = "../modules/key-vault"

  vault_name          = local.vault_name
  location            = local.location
  resource_group_name = module.resource_group.resource_group_name
  tenant_id           = local.tenant_id
  sku_name            = "standard"
  tags                = local.tags
}

module "storage" {
  source = "../modules/storage"

  storage_account_name       = local.storage_account_name
  location                   = local.location
  resource_group_name        = module.resource_group.resource_group_name
  container_name             = "documents"
  tags                       = local.tags
  log_analytics_workspace_id = module.log_analytics.workspace_id
}

module "container_registry" {
  source = "../modules/container-registry"

  registry_name                 = local.container_registry_name
  location                      = local.location
  resource_group_name           = module.resource_group.resource_group_name
  sku                           = local.container_registry_sku
  admin_enabled                 = local.container_registry_admin_enabled
  public_network_access_enabled = local.container_registry_public_network_access_enabled
  tags                          = local.tags
}
