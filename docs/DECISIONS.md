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
- **Statut** : Accepté
- **Décision** : abandonner les maquettes/couleurs Stitch au profit d'un design système autonome Apple HIG v3.0 ancré sur les couleurs exactes du logo TchadÉlan (`#0B1F44` Midnight Ink, `#F7A51C` Élan Gold, `#E13542` Crimson Spark, `#F6F7FA` Porcelain Canvas), avec primitives iOS (`HorizonSegmentedControl`, `HorizonGroupedSection`, `HorizonSheetHeader`, `HorizonSimpleMarkdown`) sans ajouter de dépendance pub.
- **Raison** : obtenir une identité forte, lisible au soleil, aérée et irréprochable sur Samsung Note 9 comme sur Android d'entrée de gamme.
