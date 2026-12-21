# ADR 0001 : région de déploiement

Date : 20 décembre 2026
Statut : accepté

## Contexte

L'abonnement Azure for Students applique une politique « Allowed resource deployment regions ». La liste a été lue avec `az policy assignment list`. Elle contient cinq régions : denmarkeast, austriaeast, italynorth, norwayeast et germanywestcentral. France Central n'en fait pas partie.

## Décision

Tout le projet est déployé en `germanywestcentral` (Francfort).

## Alternatives écartées

- Les autres régions autorisées. Italie Nord et Norvège Est conviennent aussi pour Bastion Developer, mais Francfort est la plus proche de Paris.
- Une région hors liste. La politique la refuserait.

## Conséquences

- La latence n'a pas d'importance pour ce projet.
- La liste des régions autorisées peut changer. Elle est relue avant chaque phase de déploiement.
- La disponibilité des services (SKU, fonctions) se vérifie dans la documentation officielle avant chaque `apply`.
- Bastion Developer est annoncé comme disponible en Germany West Central. À revérifier au moment du choix de l'accès administrateur.
