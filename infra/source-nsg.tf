resource "azurerm_network_security_group" "nsg_source_web" {
  name                = "nsg-${var.project_name}-source-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_network_security_rule" "source_web_allow_ssh_from_target_mgmt" {
  name                        = "Allow-SSH-From-TargetMgmt"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefixes     = azurerm_subnet.target_mgmt.address_prefixes
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg_source_web.name
}

resource "azurerm_subnet_network_security_group_association" "assoc_source_web" {
  subnet_id                 = azurerm_subnet.source_web.id
  network_security_group_id = azurerm_network_security_group.nsg_source_web.id
}

resource "azurerm_network_security_group" "nsg_source_db" {
  name                = "nsg-${var.project_name}-source-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_network_security_rule" "source_db_allow_ssh_from_target_mgmt" {
  name                        = "Allow-SSH-From-TargetMgmt"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefixes     = azurerm_subnet.target_mgmt.address_prefixes
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg_source_db.name
}

resource "azurerm_subnet_network_security_group_association" "assoc_source_db" {
  subnet_id                 = azurerm_subnet.source_db.id
  network_security_group_id = azurerm_network_security_group.nsg_source_db.id
}
