# -----------------------
# NSG: Jumpbox (Target Mgmt subnet)
# -----------------------

resource "azurerm_network_security_group" "nsg_jumpbox" {
  name                = "nsg-${var.project_name}-jumpbox"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_network_security_rule" "jumpbox_allow_ssh" {
  name                        = "Allow-SSH-From-MyIP"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.allowed_ssh_ip
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg_jumpbox.name
}

resource "azurerm_subnet_network_security_group_association" "assoc_jumpbox" {
  subnet_id                 = azurerm_subnet.target_mgmt.id
  network_security_group_id = azurerm_network_security_group.nsg_jumpbox.id
}

# -----------------------
# NSG: Web (Target Web subnet)
# - We will allow HTTP later (Phase 3/4)
# - For now, no public exposure
# -----------------------

resource "azurerm_network_security_group" "nsg_target_web" {
  name                = "nsg-${var.project_name}-target-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_subnet_network_security_group_association" "assoc_target_web" {
  subnet_id                 = azurerm_subnet.target_web.id
  network_security_group_id = azurerm_network_security_group.nsg_target_web.id
}

# -----------------------
# NSG: DB (Target DB subnet)
# - Allow Postgres ONLY from Target Web subnet
# -----------------------

resource "azurerm_network_security_group" "nsg_target_db" {
  name                = "nsg-${var.project_name}-target-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
}

resource "azurerm_network_security_rule" "target_db_allow_postgres_from_web" {
  name                        = "Allow-Postgres-From-TargetWeb"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "5432"
  source_address_prefixes     = azurerm_subnet.target_web.address_prefixes
  destination_address_prefix  = "*"
  resource_group_name         = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg_target_db.name
}

resource "azurerm_subnet_network_security_group_association" "assoc_target_db" {
  subnet_id                 = azurerm_subnet.target_db.id
  network_security_group_id = azurerm_network_security_group.nsg_target_db.id
}
