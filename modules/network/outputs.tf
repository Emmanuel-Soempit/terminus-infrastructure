# modules/network/outputs.tf

output "vnet_id" {
  value = azurerm_virtual_network.main.id
}

output "subnets" {
  value = { for k, v in azurerm_subnet.this : k => v.id }
}

output "nat_gateway_id" {
  value = azurerm_nat_gateway.main.id
}

output "nat_public_ip_id" {
  value = azurerm_public_ip.nat.id
}

output "nat_public_ip_address" {
  value = azurerm_public_ip.nat.ip_address
}