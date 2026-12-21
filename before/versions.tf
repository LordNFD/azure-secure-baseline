# Configuration naïve, écrite exprès avec de mauvaises pratiques.
# Elle ne sera JAMAIS déployée. Elle sert seulement de point de départ
# pour mesurer ce que checkov détecte, avant de corriger dans modules/.

terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

# L'identifiant d'abonnement n'est jamais écrit ici.
# Il se donne par la variable d'environnement ARM_SUBSCRIPTION_ID.
provider "azurerm" {
  features {}
}
