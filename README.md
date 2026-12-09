# TchadElan — Application Mobile (Flutter)

Application mobile officielle de **TchadElan**, la plateforme d'orientation scolaire et professionnelle pour les lycéens tchadiens (*Seconde* à *Terminale* — Tchad, Afrique, Europe).

Design System : **N'Djamena Horizon** (`#F8FAFC` / `#1E3A8A` / `#F59E0B`), optimisé pour les smartphones Android d'entrée de gamme et les connexions mobiles lentes (cache hors-ligne `EF-18`).

## Prérequis locaux

- Flutter SDK stable (`>= 3.41`) et **JDK 21** (si Android Studio embarque JDK 25, configurer `flutter config --jdk-dir /Library/Java/JavaVirtualMachines/openjdk-21.jdk/Contents/Home`)
- Backend TchadElan lancé localement (`http://127.0.0.1:8000`)
- Appareil Android (ex. Samsung Galaxy Note 9) avec débogage USB activé

## Démarrage rapide (Android via USB)

1. Accepter les licences Android (une seule fois) :
   ```zsh
   flutter doctor --android-licenses
   ```
2. Installer les dépendances et lancer les vérifications :
   ```zsh
   flutter pub get
   flutter analyze
   flutter test
   ```
3. Rediriger le port du backend local vers le téléphone branché en USB :
   ```zsh
   adb reverse tcp:8000 tcp:8000
   ```
4. Lancer l'application :
   ```zsh
   flutter run
   ```

Pour cibler un serveur distant en HTTPS :

```zsh
flutter run --dart-define=API_BASE_URL=https://api.tchadelan.td
```

## Architecture (`lib/`)

- `lib/core/config/` : configuration réseau adaptée aux connexions lentes (`AppConfig`)
- `lib/core/theme/` : tokens et thème *N'Djamena Horizon* (`HorizonColors`, `buildHorizonTheme`)
- `lib/core/widgets/` : composants réutilisables (`HorizonCard`, `HorizonStatusBadge`, `HorizonBottomNav`)
- `lib/core/network/` : client `Dio` avec stockage chiffré JWT (`SecureTokenStorage`) et rafraîchissement automatique sur `401`
- `lib/core/cache/` : store JSON hors-ligne `EF-18` (`SharedPrefsOfflineCacheStore`)
- `lib/core/logging/` : logger structuré zéro PII (`AppLogger`)
- `lib/core/router/` : routage `go_router` avec garde d'authentification et Bottom Tab Bar 5 onglets
- `lib/features/` : modules fonctionnels (`auth`, `home`, `chat`, `explore`, `dossiers`, `profile`)

## Documentation vivante & Journalisation (`docs/`)

- [`AGENTS.md`](AGENTS.md) : charte qualité, sécurité et design mobile
- [`docs/TASKS.md`](docs/TASKS.md) : suivi de l'avancement Mobile V1/V2/V3
- [`docs/CHANGELOG.md`](docs/CHANGELOG.md) : historique daté des modifications
- [`docs/ERRORS.md`](docs/ERRORS.md) : journal des bugs & incidents (`MOB-ERR-XXX`)
- [`docs/DECISIONS.md`](docs/DECISIONS.md) : décisions d'architecture (`MOB-ADR-XXX`)
- [`docs/NAPKIN.md`](docs/NAPKIN.md) : mémoire active condensée (`< 150` lignes)
- [`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md) : tokens *N'Djamena Horizon × Apple HIG Craft*
