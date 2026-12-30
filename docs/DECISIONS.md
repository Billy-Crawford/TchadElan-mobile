# Journal des Décisions d'Architecture — TchadElan Mobile

## MOB-ADR-001 — Socle Flutter V1 léger & autonome (`2026-12-09`)
- **Statut** : Accepté
- **Décision** : isoler l'app mobile dans `mobile/` (`TchadElan-mobile.git`), `minSdk = 23`, dépendances minimales (`flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`, `shared_preferences`), zéro générateur de code lourd en V1.
- **Raison** : APK compact, démarrage rapide sur Android d'entrée de gamme au Tchad, maintenabilité immédiate.

## MOB-ADR-002 — Standard Design Apple Craft × *N'Djamena Horizon* & Journalisation zéro PII (`2026-12-09`)
- **Statut** : Accepté
- **Décision** :
  1. Appliquer la rigueur HIG Apple (grille 8pt, squircles/rayons concentriques, chiffres tabulaires, haptique `HapticFeedback`, physique tactile `HorizonPressable` `100ms`, QA `360×640` à `1.3x`) sur la palette *N'Djamena Horizon*.
  2. Maintenir une journalisation à deux niveaux : traçabilité vivante (`mobile/docs/`) + logger runtime [`AppLogger`](../lib/core/logging/app_logger.dart) filtrant toute PII/secret (`token`, `password`, `email`, `phone`).
- **Raison** : offrir une expérience perçue premium et fluide (60fps sur Samsung Note 9 et appareils modestes) sans compromettre la confidentialité des lycéens mineurs.

## MOB-ADR-003 — Refonte Design System v3.0 (abandon complet de Stitch, Apple HIG × Logo TchadÉlan) (`2026-12-10`)
- **Statut** : Remplacé par `MOB-ADR-004`
- **Décision** : abandonner les maquettes/couleurs Stitch au profit d'un design système autonome Apple HIG v3.0 ancré sur les couleurs exactes du logo TchadÉlan (`#0B1F44` Midnight Ink, `#F7A51C` Élan Gold, `#E13542` Crimson Spark, `#F6F7FA` Porcelain Canvas), avec primitives iOS (`HorizonSegmentedControl`, `HorizonGroupedSection`, `HorizonSheetHeader`, `HorizonSimpleMarkdown`) sans ajouter de dépendance pub.
- **Raison** : obtenir une identité forte, lisible au soleil, aérée et irréprochable sur Samsung Note 9 comme sur Android d'entrée de gamme.

## MOB-ADR-004 — Refonte UI Néo-Suisse Graphique v4 (`2026-12-30`)
- **Statut** : Remplacé par `MOB-ADR-005`
- **Décision** : abandonner les écrans « Réglages iOS » (`#F2F2F7`, lignes répétitives, gros boutons pleine largeur, barre basse classique) au profit d'une direction **Néo-Suisse Graphique**.
- **Raison** : rejeté après test sur téléphone au profit d'une direction plus éditoriale choisie sur planches visuelles.

## MOB-ADR-005 — Direction C « Atelier » (Éditorial Serif + Menu Modale + Thème Clair/Sombre) (`2026-12-30`)
- **Statut** : Accepté
- **Décision** :
  1. Adopter la **Direction C — Atelier** validée sur capture : papier ivoire `#FAF8F4` (clair) / ardoise nuit `#11161C` (sombre), titres serif natifs (`Georgia` / `serif`), accents cobalt/sauge/ocre via `ThemeExtension<HorizonPalette>`.
  2. Remplacer la barre à 5 onglets par le **dock Atelier** : bouton `Menu` ouvrant une feuille modale complète vers les 5 sections + pilule directe `Conseiller IA` / `Retour au carnet`.
  3. Ajouter `themeModeProvider` (`ThemeMode.system` par défaut, persisté dans `SharedPreferences`, commutable dans `ProfileScreen` : `Système` / `Clair` / `Sombre`).
- **Raison** : offrir une identité originale, chaleureuse et lisible en plein jour comme de nuit sans alourdir l'APK.
