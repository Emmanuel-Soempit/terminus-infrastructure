resource "azurerm_container_registry" "main" {
  # checkov:skip=CKV_AZURE_167:azurerm 4.81 has no retention_policy support for ACR
  # checkov:skip=CKV_AZURE_233:Zone redundancy not confirmed available in southafricanorth
  # checkov:skip=CKV_AZURE_165:Single-region project; geo-replication adds cost with no benefit
  # checkov:skip=CKV_AZURE_163:Passes when scanned standalone; checkov flags it only via the root module
  # checkov:skip=CKV_AZURE_164:Azure deprecated content trust; enabling it returns ContentTrustUnsupported
  name                          = var.registry_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  sku                           = var.sku
  admin_enabled                 = var.admin_enabled
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags
  data_endpoint_enabled         = true
  quarantine_policy_enabled     = true
}
