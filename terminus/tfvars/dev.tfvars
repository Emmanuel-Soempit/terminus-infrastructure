owner            = "chigirlat"
managed_by       = "terraform"
location         = "southafricanorth"
location_short   = "sfn"
subscription_id  = "my-subscription-id"
tenant_id        = "my-tenant-id"
environment      = "dev"
project_name     = "terminus"
vnet_name        = "vnet"
address_space    = "10.10.0.0/16"
nat_gateway_name = "nat"
subnets = {
  "snet-appgw" = {
    prefix      = "10.10.0.0/24"
    nat_gateway = false
  }
  "snet-private-endpoints" = {
    prefix      = "10.10.1.0/24"
    nat_gateway = false
  }
  "AzureBastionSubnet" = {
    prefix      = "10.10.2.0/26"
    nat_gateway = false
  }
  "snet-ops" = {
    prefix      = "10.10.3.0/27"
    nat_gateway = true
  }
  "snet-aks" = {
    prefix      = "10.10.4.0/22"
    nat_gateway = true
  }
}
log_analytics_workspace_name                     = "log"
log_analytics_retention_in_days                  = 30
log_analytics_sku                                = "PerGB2018"
container_registry_sku                           = "Premium"
container_registry_admin_enabled                 = false
container_registry_public_network_access_enabled = false

