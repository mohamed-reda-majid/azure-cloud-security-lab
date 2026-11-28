# Keep NSG rules inline during initial import to match the exported NSG objects.
# Do NOT add standalone azurerm_network_security_rule resources for these rules.

resource "azurerm_network_security_group" "web" {
  name                = "nsg-majid-web"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  tags                = local.existing_tags

  security_rule {
    name                       = "Allow-Mgmt-to-Web-SSH"
    description                = ""
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.10.3.0/24"
    destination_address_prefix = "10.10.1.0/24"
  }

  security_rule {
    name                       = "Deny-VNet-Lateral-Inbound"
    description                = "Block lateral inbound traffic by default"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-majid-app"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  tags                = local.existing_tags

  security_rule {
    name                       = "Allow-Web-to-App-HTTPS"
    description                = ""
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "10.10.1.0/24"
    destination_address_prefix = "10.10.2.0/24"
  }

  security_rule {
    name                       = "Allow-Mgmt-to-App-SSH"
    description                = ""
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.10.3.0/24"
    destination_address_prefix = "10.10.2.0/24"
  }

  security_rule {
    name                       = "Deny-VNet-Lateral-Inbound"
    description                = "Block lateral inbound traffic by default"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_security_group" "management" {
  name                = "nsg-majid-management"
  location            = data.azurerm_resource_group.lab.location
  resource_group_name = data.azurerm_resource_group.lab.name
  tags                = local.existing_tags

  security_rule {
    name                       = "Deny-VNet-Lateral-Inbound"
    description                = "Block lateral inbound traffic by default"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}
