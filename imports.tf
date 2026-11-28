# REVIEW FIRST. This is intentionally NOT named imports.tf.
# The resources listed here ALREADY exist in Azure. Do NOT run apply until
# a human has checked every import and reviewed a complete terraform plan.
# Copy imports.tf.example to imports.tf only when ready to import the live lab.
# Terraform v1.5+ supports import blocks. The Azure subscription is supplied
# through var.subscription_id in your local terraform.tfvars.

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
