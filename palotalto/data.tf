# Get the vwan to establish the connection to the spoke vnet
data "azurerm_virtual_hub" "vwan" {
  name                = "vhub-alz-vwan-eus-conn"
  resource_group_name = "rg-alz-vwan-eus-conn"
}
