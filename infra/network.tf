resource "azurerm_resource_group" "rg" {
  name     = "rg-${var.project_name}"
  location = var.location
  tags     = local.tags
}

# -----------------------
# Virtual Networks
# -----------------------

resource "azurerm_virtual_network" "vnet_source" {
  name                = "vnet-${var.project_name}-source"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.10.0.0/16"]
  tags                = local.tags
}

resource "azurerm_virtual_network" "vnet_target" {
  name                = "vnet-${var.project_name}-target"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.20.0.0/16"]
  tags                = local.tags
}

# -----------------------
# Subnets - Source
# -----------------------

resource "azurerm_subnet" "source_web" {
  name                 = "snet-${var.project_name}-source-web"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet_source.name
  address_prefixes     = ["10.10.1.0/24"]
}

resource "azurerm_subnet" "source_db" {
  name                 = "snet-${var.project_name}-source-db"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet_source.name
  address_prefixes     = ["10.10.2.0/24"]
}

# -----------------------
# Subnets - Target
# -----------------------

resource "azurerm_subnet" "target_web" {
  name                 = "snet-${var.project_name}-target-web"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet_target.name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_subnet" "target_db" {
  name                 = "snet-${var.project_name}-target-db"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet_target.name
  address_prefixes     = ["10.20.2.0/24"]
}

resource "azurerm_subnet" "target_mgmt" {
  name                 = "snet-${var.project_name}-target-mgmt"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet_target.name
  address_prefixes     = ["10.20.10.0/24"]
}
