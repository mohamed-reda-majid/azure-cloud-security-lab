output "virtual_network_id" {
  description = "ID of the existing Azure virtual network."
  value       = azurerm_virtual_network.cloudsec.id
}

output "subnet_ids" {
  description = "IDs of the three isolated network segments."
  value = {
    web        = azurerm_subnet.web.id
    app        = azurerm_subnet.app.id
    management = azurerm_subnet.management.id
  }
}

output "network_security_group_ids" {
  description = "IDs of the subnet network security groups."
  value = {
    web        = azurerm_network_security_group.web.id
    app        = azurerm_network_security_group.app.id
    management = azurerm_network_security_group.management.id
  }
}
