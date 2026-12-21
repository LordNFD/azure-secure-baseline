# ADR 0003 : un seul environnement (demo)

Date : 20 décembre 2026
Statut : accepté

## Contexte

Le crédit d'Azure for Students est limité (100 $ annoncés). Les ressources sont détruites à la fin de chaque session pour ne pas le consommer.

## Décision

Un seul environnement, `envs/demo`. Les briques réutilisables vivent dans `modules/`, ce qui permet d'en ajouter d'autres plus tard.

## Alternatives écartées

- Deux environnements (dev et prod). Plus proche d'un cas réel, mais le coût et la complexité doublent, sans rien apporter de plus à la démonstration.

## Conséquences

- Ajouter un environnement demandera de copier le dossier `envs/demo` et d'adapter son fichier de backend.
- La détection de dérive planifiée sera limitée à une petite couche permanente (état, identité de la CI), puisque le reste est détruit après chaque session. À préciser au moment de la CI.
