output "location" {
  value = var.location
}
output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "vnet_source_name" {
  value = azurerm_virtual_network.vnet_source.name
}

output "vnet_target_name" {
  value = azurerm_virtual_network.vnet_target.name
}

output "subnet_target_mgmt_id" {
  value = azurerm_subnet.target_mgmt.id
}

output "subnet_target_web_id" {
  value = azurerm_subnet.target_web.id
}

output "subnet_target_db_id" {
  value = azurerm_subnet.target_db.id
}

output "jumpbox_public_ip" {
  value = azurerm_public_ip.pip_jumpbox.ip_address
}

output "source_web_private_ip" {
  value = azurerm_network_interface.nic_source_web.private_ip_address
}

output "source_db_private_ip" {
  value = azurerm_network_interface.nic_source_db.private_ip_address
}

output "target_web_private_ip" {
  value = azurerm_network_interface.nic_target_web.private_ip_address
}

output "target_db_private_ip" {
  value = azurerm_network_interface.nic_target_db.private_ip_address
}
