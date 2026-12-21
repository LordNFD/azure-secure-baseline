# Chaque bloc contient des erreurs voulues, signalées en commentaire.
# Ces erreurs sont corrigées une par une dans les phases 4 et 5.

locals {
  region = "germanywestcentral"
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "main" {
  name     = "rg-asb-before"
  location = local.region
  # Erreur voulue : aucune étiquette (propriétaire, projet).
}

# Réseau

resource "azurerm_virtual_network" "main" {
  name                = "vnet-before"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "main" {
  name                 = "snet-before"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.1.0/24"]
  # Erreur voulue : pas de groupe de sécurité réseau associé au sous-réseau.
}

resource "azurerm_network_security_group" "main" {
  name                = "nsg-before"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Erreur voulue : SSH ouvert à tout Internet.
  security_rule {
    name                       = "ssh-ouvert"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  # Erreur voulue : RDP ouvert à tout Internet.
  security_rule {
    name                       = "rdp-ouvert"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# Stockage

resource "azurerm_storage_account" "main" {
  name                     = "stasbbefore001"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  # Erreurs voulues : accès public aux blobs, HTTP autorisé,
  # clé partagée active, réseau ouvert à tous.
  # Le TLS ancien n'est plus possible : le fournisseur refuse
  # tout autre choix que TLS1_2, donc la ligne est retirée.
  allow_nested_items_to_be_public = true
  https_traffic_only_enabled      = false
  shared_access_key_enabled       = true
  # Le réseau public reste ouvert, c'est le comportement par défaut.
  # L'argument public_network_access_enabled est obsolète, donc non écrit.
}

# Coffre de secrets

resource "azurerm_key_vault" "main" {
  name                = "kv-asb-before-001"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  # Erreurs voulues : pas de protection contre la purge,
  # pas de modèle RBAC, accès public ouvert, pas de règle réseau.
  purge_protection_enabled      = false
  soft_delete_retention_days    = 7
  rbac_authorization_enabled    = false
  public_network_access_enabled = true
}

# Erreur voulue : mot de passe écrit en clair dans le code.
# C'est un faux mot de passe, il n'ouvre rien.
resource "azurerm_key_vault_secret" "db" {
  name         = "mot-de-passe-base"
  value        = "Faux-Mot-De-Passe-123!"
  key_vault_id = azurerm_key_vault.main.id
  # Erreur voulue : pas de date d'expiration ni de type de contenu.
}

# Erreur voulue : aucune journalisation (pas de diagnostic, pas de Log Analytics).
