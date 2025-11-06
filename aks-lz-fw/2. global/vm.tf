# Create a network interface for the VM
resource "azurerm_network_interface" "jumpbox" {
  name                = "nic-vmjump${var.environment}${local.short_location}"
  resource_group_name = azurerm_resource_group.global["mgmt-conn"].name
  location            = local.location
  tags                = local.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.jumpbox.id
    private_ip_address_allocation = "Dynamic"
  }
}

# Create a Linux VM to be used for management
resource "azurerm_linux_virtual_machine" "jumpbox" {
  name                            = "vmjump${var.environment}${local.short_location}"
  resource_group_name             = azurerm_resource_group.global["mgmt"].name
  location                        = local.location
  size                            = "Standard_B2als_v2"
  tags                            = local.tags
  admin_username                  = "adminuser"
  disable_password_authentication = true

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  network_interface_ids = [azurerm_network_interface.jumpbox.id]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("files/id_rsa.pub")
  }

  provision_vm_agent = true

  lifecycle {
    ignore_changes = [identity, patch_assessment_mode]
  }
}