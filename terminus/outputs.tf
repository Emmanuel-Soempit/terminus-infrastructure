output "vnet_id" {
  value = module.network.vnet_id
}

output "subnets" {
  value = module.network.subnets
}

output "log_analytics_workspace_id" {
  value = module.log_analytics.workspace_id
}

output "vault_uri" {
  value = module.key_vault.vault_uri
}

output "storage_account_name" {
  value = module.storage.storage_account_name
}

output "container_registry_login_server" {
  value = module.container_registry.login_server
}