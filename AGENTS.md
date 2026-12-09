# Charte d'ingénierie — TchadElan Mobile (`mobile/`)

## 1. Discipline & Économie de contexte
- Lire [`docs/NAPKIN.md`](docs/NAPKIN.md) et [`docs/TASKS.md`](docs/TASKS.md) en début de session.
- **YAGNI strict** : aucune dépendance ni abstraction spéculative ; garder l'APK léger pour Android entrée de gamme au Tchad.

## 2. Artisanat UI Apple & Performance
- Respecter [`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md) et activer les skills `.agents/skills/apple-hig-craft`, `apple-motion-haptics` et `flutter-ui-qa-polish` pour chaque écran.
- Vérifier zéro débordement à `360 × 640` et `textScaler 1.3x`, et couvrir les 4 états (chargement squelette, contenu, vide, erreur/hors-ligne `EF-18`).

## 3. Sécurité & Journalisation runtime
- Utiliser [`AppLogger`](lib/core/logging/app_logger.dart) (zéro PII / zéro jeton JWT / zéro mot de passe dans les logs).
- Stocker les jetons uniquement dans `TokenStorage` (`FlutterSecureStorage`).

## 4. Protocole de traçabilité & Vérification (obligatoire)
1. Toute évolution notable → mettre à jour [`docs/TASKS.md`](docs/TASKS.md) et [`docs/CHANGELOG.md`](docs/CHANGELOG.md).
2. Tout bug/incident → consigner dans [`docs/ERRORS.md`](docs/ERRORS.md) (`MOB-ERR-XXX`) et résumer dans [`docs/NAPKIN.md`](docs/NAPKIN.md) (`< 150` lignes).
3. Toute décision d'architecture → consigner dans [`docs/DECISIONS.md`](docs/DECISIONS.md) (`MOB-ADR-XXX`).
4. Exécuter `flutter analyze` et `flutter test` après la dernière édition ; ne jamais exécuter `git commit` ni `git push` (proposer les commandes).
