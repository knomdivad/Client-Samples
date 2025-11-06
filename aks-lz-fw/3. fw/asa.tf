## Accepet the Cisco Marketplace Agreement
resource "azurerm_marketplace_agreement" "cisco_asa" {
  count     = terraform.workspace == "central" ? 1 : 0
  publisher = local.publisher
  offer     = local.offer
  plan      = local.plan
}

## Generate a random password for each region
resource "random_password" "asapassword" {
  length           = 15
  special          = true
  override_special = "_%@"
}

## Firewalls and NICs
# Network interaces
resource "azurerm_network_interface" "asa" {
  for_each            = { for x in local.allnics : "${x[1]}-${x[0]}" => x }
  name                = "nic-asa-${split("-", each.key)[0]}-${local.enviornment}-${local.short_location}-${split("-", each.key)[1]}"
  resource_group_name = data.azurerm_resource_group.hub.name
  location            = local.location
  tags                = local.tags

  ip_configuration {
    name                          = "ipconfig"
    subnet_id                     = azurerm_subnet.asa["${split("-", each.key)[0]}"].id
    private_ip_address_allocation = "Static"
    private_ip_address            = cidrhost(azurerm_subnet.asa["${split("-", each.key)[0]}"].address_prefixes[0], parseint(split("-", each.key)[1], 10) + 3)
    public_ip_address_id          = split("-", each.key)[0] == "mgmt" ? azurerm_public_ip.mgmt[parseint(split("-", each.key)[1], 10) - 1].id : null
  }
}

resource "azurerm_linux_virtual_machine" "asa" {
  count                           = 2
  name                            = "vm-asa-${local.enviornment}-${local.short_location}-0${count.index + 1}"
  resource_group_name             = data.azurerm_resource_group.hub.name
  location                        = local.location
  size                            = "Standard_DS3_v2"
  admin_username                  = "admin"
  admin_password                  = random_password.asapassword.result
  tags                            = local.tags
  disable_password_authentication = false

  network_interface_ids = [
    azurerm_network_interface.asa["mgmt-0${count.index + 1}"].id,
    azurerm_network_interface.asa["out-0${count.index + 1}"].id,
    azurerm_network_interface.asa["in-0${count.index + 1}"].id,
  ]


  plan {
    name      = local.plan
    publisher = local.publisher
    product   = local.offer
  }

  os_disk {
    name                 = "osdisk-asa-prd-${local.short_location}-0${count.index + 1}"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = local.publisher
    offer     = local.offer
    sku       = local.sku
    version   = local.version
  }

  boot_diagnostics {
    storage_account_uri = null
  }

  lifecycle {
    ignore_changes = [
      identity
    ]
  }
}