resource "azurerm_storage_account" "main" {
  # checkov:skip=CKV_AZURE_33:Premium tier has no Queue service to log
  # checkov:skip=CKV_AZURE_206:LRS is sufficient for a personal project; ZRS doubles cost
  # checkov:skip=CKV2_AZURE_33:Private endpoints out of scope for this project
  # checkov:skip=CKV2_AZURE_1:Platform-managed encryption is sufficient for a personal project
  name                            = var.storage_account_name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  account_tier                    = "Premium"
  account_kind                    = "StorageV2"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  tags                            = var.tags
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false

  sas_policy {
    expiration_period = "1.00:00:00"
  }

  blob_properties {
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_storage_container" "documents" {
  # checkov:skip=CKV2_AZURE_21:Blob read logging is configured via azurerm_monitor_diagnostic_setting; checkov only recognises the legacy azurerm_log_analytics_storage_insights resource
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.main.id
  container_access_type = "private"


  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_monitor_diagnostic_setting" "blob" {
  # checkov:skip=CKV2_AZURE_21:Blob read logging is configured via azurerm_monitor_diagnostic_setting; checkov only recognises the legacy azurerm_log_analytics_storage_insights resource
  name                       = "blob-read-logs"
  target_resource_id         = "${azurerm_storage_account.main.id}/blobServices/default"
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "StorageRead"
  }
}