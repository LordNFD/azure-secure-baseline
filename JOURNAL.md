# Journal de bord

## 20 décembre 2026

Début du projet. Mon abonnement Azure for Students n'autorise que cinq régions, et France Central n'en fait pas partie. J'ai lu la liste avec `az policy assignment list`. Je prends Allemagne Centre-Ouest (germanywestcentral), la plus proche de Paris.

Git n'était pas installé sur mon PC. Même après l'installation, `git` restait inconnu tant que je n'avais pas rouvert PowerShell (le PATH ne se recharge pas dans une fenêtre déjà ouverte).

J'ai demandé une version de référence du `.gitignore` plutôt que de l'écrire seul, pour gagner du temps. Ce que je retiens : l'état Terraform ne doit jamais être commité, mais le fichier `.terraform.lock.hcl` doit l'être.

gitleaks passe avant chaque commit, et sur tout l'historique avant la publication.

Le TP de groupe avait laissé des ressources dans mon abonnement (deux machines virtuelles, une IP publique, un Key Vault). Elles consommaient mon crédit : 5,18 € de coût affiché sur la période, 8,30 € prévus. J'ai supprimé le groupe `rg-tp-securite`.

Le tenant de l'université fait expirer la MFA vite. La suppression a échoué avec l'erreur AADSTS50078. Il a fallu refaire `az login` avec `--claims-challenge`. Au passage, j'ai collé la commande avec des textes d'exemple entre chevrons au lieu des vraies valeurs, ce qui a produit une erreur sans rapport.

Windows bloque par défaut l'exécution des scripts `.ps1`. Je lance le script avec `powershell -ExecutionPolicy Bypass -File`, ce qui ne change rien à la configuration de mon PC.

Le compte de stockage a d'abord échoué avec `SubscriptionNotFound`, un message trompeur. La vraie cause : le fournisseur `Microsoft.Storage` n'était pas enregistré sur mon abonnement. `az provider register --namespace Microsoft.Storage` a réglé le problème.

Autre piège : `az` est un fichier `.cmd`, et PowerShell 5.1 retire les guillemets des arguments sans espace. `--query "length(@)"` est devenu `length(@)` pour cmd.exe, qui a planté avec `-o était inattendu`. J'ai remplacé la requête par `[0].id`.

Le script de bootstrap crée le compte de stockage de l'état avec TLS 1.2, sans accès public, sans clé partagée, avec versions et suppression douce de 7 jours. Je l'ai vérifié en relisant les propriétés avec `az storage account show`.

Crédit restant : le portail Azure Sponsorships répond que mon compte n'a pas de parrainage actif, et le portail Azure n'a pas de page de crédits. Je l'ai donc calculé. Le coût réel sur les 30 derniers jours (du 22 novembre au 21 décembre) est de 7,68 €, pour un crédit de départ de 100. Il me reste donc environ 92 (le crédit est annoncé en dollars et le coût s'affiche en euros, donc c'est une approximation). Ce coût vient surtout du TP de groupe, pas du bootstrap.

J'ai créé un budget de 20 € par mois sur l'abonnement (budget-asb-20eur), avec une alerte à 50 % (10 €) et une à 90 % (18 €), envoyées par e-mail. Microsoft indique que cette offre n'est pas prise en charge par Cost Management, mais la création a fonctionné. Reste à voir si les alertes arrivent vraiment, la première évaluation prend quelques heures. Un budget n'arrête rien, il prévient seulement. Je continue donc à détruire les ressources à la fin de chaque session.
