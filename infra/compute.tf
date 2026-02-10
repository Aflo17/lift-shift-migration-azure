data "local_file" "ssh_key" {
  filename = var.ssh_public_key_path
}

data "local_file" "cloud_init_jumpbox" {
  filename = "${path.module}/cloud-init/jumpbox.yml"
}

data "local_file" "cloud_init_web" {
  filename = "${path.module}/cloud-init/web.yml"
}

data "local_file" "cloud_init_db" {
  filename = "${path.module}/cloud-init/db.yml"
}

# Public IP for Jumpbox ONLY
resource "azurerm_public_ip" "pip_jumpbox" {
  name                = "pip-${var.project_name}-jumpbox"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

# NICs
resource "azurerm_network_interface" "nic_jumpbox" {
  name                = "nic-${var.project_name}-jumpbox"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.target_mgmt.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip_jumpbox.id
  }

  tags = local.tags
}

resource "azurerm_network_interface" "nic_source_web" {
  name                = "nic-${var.project_name}-source-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.source_web.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.tags
}

resource "azurerm_network_interface" "nic_source_db" {
  name                = "nic-${var.project_name}-source-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.source_db.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.tags
}

resource "azurerm_network_interface" "nic_target_web" {
  name                = "nic-${var.project_name}-target-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.target_web.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.tags
}

resource "azurerm_network_interface" "nic_target_db" {
  name                = "nic-${var.project_name}-target-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.target_db.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = local.tags
}

# VMs (all small + cheap)
resource "azurerm_linux_virtual_machine" "vm_jumpbox" {
  name                = "vm-${var.project_name}-jumpbox"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_B1s"
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_jumpbox.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = data.local_file.ssh_key.content
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  custom_data = base64encode(data.local_file.cloud_init_jumpbox.content)

  tags = local.tags
}

resource "azurerm_linux_virtual_machine" "vm_source_web" {
  name                = "vm-${var.project_name}-source-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_F1s"
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_source_web.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = data.local_file.ssh_key.content
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  custom_data = base64encode(data.local_file.cloud_init_web.content)

  tags = local.tags
}

resource "azurerm_linux_virtual_machine" "vm_source_db" {
  name                = "vm-${var.project_name}-source-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_B1s"
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_source_db.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = data.local_file.ssh_key.content
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  custom_data = base64encode(data.local_file.cloud_init_db.content)

  tags = local.tags
}

resource "azurerm_linux_virtual_machine" "vm_target_web" {
  name                = "vm-${var.project_name}-target-web"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_F1s"
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_target_web.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = data.local_file.ssh_key.content
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  custom_data = base64encode(data.local_file.cloud_init_web.content)

  tags = local.tags
}

resource "azurerm_linux_virtual_machine" "vm_target_db" {
  name                = "vm-${var.project_name}-target-db"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_B1s"
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.nic_target_db.id
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = data.local_file.ssh_key.content
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  custom_data = base64encode(data.local_file.cloud_init_db.content)

  tags = local.tags
}
