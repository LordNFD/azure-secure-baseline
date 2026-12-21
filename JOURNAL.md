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

## 21 décembre 2026

Pour la configuration naïve du dossier `before/`, je voulais forcer TLS 1.0 sur le compte de stockage. `terraform validate` refuse : la version 5 du fournisseur azurerm n'accepte que `TLS1_2`. J'ai retiré la ligne et laissé un commentaire. Un attribut était aussi marqué comme déprécié (`public_network_access_enabled` sur le compte de stockage). Je l'ai retiré aussi, la valeur par défaut laisse l'accès ouvert.

Le fichier `checkov.exe` n'existe pas dans mon environnement Python sous Windows, il n'y a que `checkov.cmd`. Je lance donc `python.exe -m checkov.main`.

Premier scan de `before/` : 28 contrôles réussis, 21 échoués, sur 7 ressources. Le rapport est dans `reports/checkov-avant.txt`. Deux limites de checkov m'ont surpris. Le contrôle CKV_AZURE_3 (HTTPS obligatoire) passe alors que `https_traffic_only_enabled = false`, parce qu'il lit encore l'ancien nom de l'attribut. Et le faux mot de passe écrit en clair dans le Key Vault n'est détecté ni par checkov ni par gitleaks. Je ne dois donc pas croire qu'un scan vert veut dire que tout va bien.

Pour combler le premier trou, j'ai écrit trois règles checkov personnalisées : HTTPS obligatoire, RBAC sur le Key Vault, étiquettes `owner` et `project` sur les groupes de ressources. Premier piège : checkov charge tout seul le fichier `.checkov.yaml` du dossier courant. Depuis la racine, il ignorait `before/` (je l'y avais exclu exprès) et mes règles semblaient ne rien faire. Je lance maintenant le test depuis `before/` avec `--external-checks-dir`. Résultat : 28 réussis, 24 échoués, avec mes trois règles bien présentes.

Les contrôles tournent sur chaque pull request avec GitHub Actions : format, validation, tflint, puis checkov. Le dossier `.github` est protégé pour l'outil qui m'aide, j'ai donc créé le fichier du workflow moi-même dans VS Code.

Preuve que le blocage marche : j'ai ouvert une pull request volontairement non conforme (un groupe de ressources sans étiquettes et un compte de stockage sans HTTPS). Format et tflint sont passés, checkov a échoué avec 4 contrôles réussis et 13 échoués, dont mes règles CKV2_ASB_1 et CKV2_ASB_3. Je l'ai fermée sans la fusionner.

Au départ, le bouton de fusion restait actif malgré la croix rouge, car rien n'obligeait à attendre les contrôles. J'ai donc créé une règle sur la branche `main` (ruleset `proteger-main`) : pull request obligatoire, les deux contrôles requis, pas de force push, pas de suppression, aucun contournement. Depuis, le bouton est grisé sur la pull request de preuve. GitHub m'a demandé mon mot de passe pour la créer, et la première tentative a échoué parce que la fenêtre s'était fermée.

À faire : trouver un moyen de détecter un secret écrit en dur dans le code Terraform, sinon l'écrire dans les limites du projet.
