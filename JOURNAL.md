# Journal de bord

## 20 décembre 2026

Début du projet. Mon abonnement Azure for Students n'autorise que cinq régions, et France Central n'en fait pas partie. J'ai lu la liste avec `az policy assignment list`. Je prends Allemagne Centre-Ouest (germanywestcentral), la plus proche de Paris.

Git n'était pas installé sur mon PC. Même après l'installation, `git` restait inconnu tant que je n'avais pas rouvert PowerShell (le PATH ne se recharge pas dans une fenêtre déjà ouverte).

J'ai demandé une version de référence du `.gitignore` plutôt que de l'écrire seul, pour gagner du temps. Ce que je retiens : l'état Terraform ne doit jamais être commité, mais le fichier `.terraform.lock.hcl` doit l'être.

gitleaks passe avant chaque commit, et sur tout l'historique avant la publication.