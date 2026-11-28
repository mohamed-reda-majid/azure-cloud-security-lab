# Azure Cloud Security Lab - Terraform Import History
# 10 existing Azure resources were successfully imported into Terraform.
# Resource IDs use variables to avoid exposing subscription identifiers.
# Import blocks are retained as documentation of the migration to IaC.
# Always review terraform plan before applying infrastructure changes.

import {
  to = azurerm_virtual_network.cloudsec
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/virtualNetworks/vnet-majid-cloudsec"
}

import {
  to = azurerm_network_security_group.web
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/networkSecurityGroups/nsg-majid-web"
}

import {
  to = azurerm_network_security_group.app
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/networkSecurityGroups/nsg-majid-app"
}

import {
  to = azurerm_network_security_group.management
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/networkSecurityGroups/nsg-majid-management"
}

import {
  to = azurerm_subnet.web
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/virtualNetworks/vnet-majid-cloudsec/subnets/snet-web"
}

import {
  to = azurerm_subnet.app
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/virtualNetworks/vnet-majid-cloudsec/subnets/snet-app"
}

import {
  to = azurerm_subnet.management
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/virtualNetworks/vnet-majid-cloudsec/subnets/snet-management"
}

# The association resource is imported by its subnet ID, too.
import {
  to = azurerm_subnet_network_security_group_association.web
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/virtualNetworks/vnet-majid-cloudsec/subnets/snet-web"
}

import {
  to = azurerm_subnet_network_security_group_association.app
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/virtualNetworks/vnet-majid-cloudsec/subnets/snet-app"
}

import {
  to = azurerm_subnet_network_security_group_association.management
  id = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Network/virtualNetworks/vnet-majid-cloudsec/subnets/snet-management"
}
