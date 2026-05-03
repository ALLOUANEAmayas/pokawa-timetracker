# pokawa-timetracker

Application mobile Flutter de gestion des pointages pour une équipe de restauration rapide.

Développée dans le cadre de mon travail de manager chez Pokawa Cesson pour remplacer
le suivi manuel sur Excel : oublis de pointage, pas de visibilité temps réel, erreurs de saisie.

## Stack

Flutter / Dart · Supabase (base de données et auth) · PostgreSQL

## Fonctionnalités

- Connexion biométrique (empreinte / PIN) avec sélection du rôle
- Pointage entrée/sortie des employés
- Dashboard temps réel : qui est présent, heures du jour
- Gestion des employés et de leurs profils
- Rapports horaires exportables
- Gestion des demandes de congés

## Installation

1. Cloner le dépôt
2. Copier `env.json.example` vers `env.json` et remplir les clés Supabase
3. `flutter pub get`
4. `flutter run`

## Ce que j'ai appris

Intégration Supabase dans Flutter (realtime, auth, RLS), architecture par feature (presentation/models/services),
gestion des états asynchrones, connexion biométrique sur Android.

## Auteur

Amayas ALLOUANE
