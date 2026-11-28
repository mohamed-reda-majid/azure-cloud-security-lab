provider "azurerm" {
  features {}

  # AzureRM 4.x requires an explicit subscription ID for Azure CLI login.
  subscription_id = var.subscription_id
}
