# Fichier de preuve. Il ne sera jamais fusionné dans main.
# Il est bien formaté et valide, mais il enfreint mes règles de sécurité.
# Le but : voir les contrôles de pull request passer au rouge.

resource "azurerm_resource_group" "preuve" {
  name     = "rg-preuve"
  location = "germanywestcentral"
}

resource "azurerm_storage_account" "preuve" {
  name                       = "stasbpreuve001"
  resource_group_name        = azurerm_resource_group.preuve.name
  location                   = azurerm_resource_group.preuve.location
  account_tier               = "Standard"
  account_replication_type   = "LRS"
  https_traffic_only_enabled = false
}
