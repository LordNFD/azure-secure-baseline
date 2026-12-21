# ADR 0002 : état Terraform distant dans un stockage Azure

Date : 20 décembre 2026
Statut : accepté

## Contexte

Terraform garde l'état de l'infrastructure dans un fichier. Ce fichier contient des identifiants et parfois des valeurs sensibles. En local, il peut être perdu ou commité par erreur. Le projet détruit ses ressources à la fin de chaque session, donc l'état doit survivre à ces destructions.

## Décision

- Le fichier d'état est stocké dans un compte de stockage Azure, dans un groupe de ressources permanent (`rg-asb-tfstate-gwc`), séparé des ressources du projet.
- L'accès se fait uniquement par Entra ID, la clé partagée est désactivée. Le rôle `Storage Blob Data Contributor` est attribué sur le compte.
- TLS 1.2 minimum, HTTPS obligatoire, aucun accès public anonyme.
- Versions des blobs et suppression douce de 7 jours, pour récupérer un état écrasé ou supprimé.
- Réplication locale (LRS).
- Le verrouillage repose sur le mécanisme natif des blobs Azure, géré par le backend `azurerm`.
- Un script PowerShell (`bootstrap/bootstrap.ps1`) crée ces ressources. Il peut être relancé sans danger.
- Le fichier `envs/demo/backend.hcl` contient le nom du compte. Il est ignoré par Git, un modèle est fourni (`backend.hcl.example`).

## Alternatives écartées

- État local : risque de perte et de fuite.
- Accès par clé de compte : un secret de plus à protéger.
- Créer le stockage avec Terraform puis migrer l'état : plus élégant, mais la migration est plus délicate à expliquer. Le script est plus simple à lire.

## Conséquences

- Être Owner de l'abonnement ne suffit pas, il faut aussi un rôle sur les données du stockage.
- Pas de filtrage par adresse IP, car les exécuteurs GitHub changent d'adresse. La protection repose sur l'authentification Entra. Cette limite sera écrite dans le README.
- Le fournisseur de ressources `Microsoft.Storage` doit être enregistré sur l'abonnement. Ce n'était pas le cas au départ.
