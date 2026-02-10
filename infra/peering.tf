resource "azurerm_virtual_network_peering" "source_to_target" {
  name                      = "peer-source-to-target"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.vnet_source.name
  remote_virtual_network_id = azurerm_virtual_network.vnet_target.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}

resource "azurerm_virtual_network_peering" "target_to_source" {
  name                      = "peer-target-to-source"
  resource_group_name       = azurerm_resource_group.rg.name
  virtual_network_name      = azurerm_virtual_network.vnet_target.name
  remote_virtual_network_id = azurerm_virtual_network.vnet_source.id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
