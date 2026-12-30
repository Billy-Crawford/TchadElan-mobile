# Changelog — TchadElan Mobile (Flutter)

Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/). Chaque évolution notable est consignée ici avec sa date (`YYYY-MM-DD`).

## [Unreleased]

### Added — 2026-12-09 (`V1-MOB-01` — Socle Flutter & Design System *N'Djamena Horizon*)
- Initialisation du projet Flutter `tchadelan_mobile` (`minSdk = 23`, `INTERNET` + `usesCleartextTraffic` debug-only pour `adb reverse` sur Samsung Galaxy Note 9).
- Thème Material 3 **N'Djamena Horizon** (`HorizonColors`, `buildHorizonTheme`, `HorizonCard`, `HorizonStatusBadge`, `HorizonBottomNav` 5 onglets avec point indicateur ambre).
- Réseau & hors-ligne `EF-18` : `SecureTokenStorage` (Keystore/Keychain), `createApiDio` avec `QueuedInterceptorsWrapper` (refresh JWT auto sur `401`), `ApiException`, `SharedPrefsOfflineCacheStore`.
- Routage `go_router` (`StatefulShellRoute.indexedStack`) avec garde JWT Riverpod (`AuthSessionNotifier`) et 8 tests unitaires/widgets verts.

### Added — 2026-12-09 (Journalisation & Artisanat UI façon Apple)
- Mise en place du système complet de documentation vivante autonome dans `mobile/docs/` (`TASKS.md`, `CHANGELOG.md`, `ERRORS.md`, `DECISIONS.md`, `NAPKIN.md`, `DESIGN_SYSTEM.md`) et charte `mobile/AGENTS.md`.
- Ajout de [`AppLogger`](../lib/core/logging/app_logger.dart) (journal structuré runtime avec masquage automatique des secrets/PII) branché sur le client HTTP `Dio`.
- Ajout de [`HorizonPressable`](../lib/core/widgets/horizon_pressable.dart) (compression tactile `0.975` sur `100ms`, respect de `disableAnimations`) et retour haptique Apple (`HapticFeedback.selectionClick`) sur [`HorizonBottomNav`](../lib/core/widgets/horizon_bottom_nav.dart).
- Vérification qualité UI sur écran étroit (`360×640` à `textScaler 1.3x`) sans aucun débordement.

### Added — 2026-12-09 (Jalon M2 — `V1-MOB-02` Auth gratuite & Test RIASEC)
- Authentification complète (`AuthRepository`, `AuthSessionNotifier` connecté au signal d'expiration JWT, `AuthLandingScreen`, `LoginScreen` avec gestion `403` activation, `RegisterScreen` avec téléphone `+235` & modale CGU Apple-style, `VerifyEmailScreen` activation/renvoi).
- Onboarding profil scolaire (`OnboardingProfileScreen` `EF-10` : classe, série, matières, mobilité, budget) et questionnaire RIASEC interactif (`OrientationTestScreen` 4 états + `HorizonPressable` Likert, `OrientationResultScreen` classement 100 % neutre & chiffres tabulaires `EF-11`).
- Tests unitaires & widgets (`auth_flow_test.dart`, `orientation_flow_test.dart`) incluant la validation `360×640` à `textScaler 1.3x`.

### Fixed — 2026-12-09 (`MOB-ERR-001` — Compatibilité JDK 21 / Gradle 8.14)
- Basculement du JDK Flutter vers `OpenJDK 21.0.11` (le JBR `25.0.4.1` d'Android Studio bloquant Gradle `8.14`) et validation complète de `flutter build apk --debug`.

### Added & Changed — 2026-12-09 (Design System 2.0, Session "Rester connecté", `V1-MOB-03` & `V1-MOB-04`)
- Refonte visuelle *N'Djamena Horizon 2.0* inspirée des maquettes Stitch (`HorizonColors` tonal `#F8F9FF` / `#00236F` / `#FEA619`, cartes squircles `ContinuousRectangleBorder` à ombre indigo douce, barre de navigation à pillule active).
- Contrôle explicite de persistance de session dans `TokenStorage` + switch **"Rester connecté sur cet appareil"** dans `LoginScreen` (désactivé par défaut pour téléphones partagés en famille).
- Implémentation complète du **Dashboard Élève (`V1-MOB-03`)** (`dashboardDataProvider`, accueil personnalisé, barre de progression bicolore, carte gradient Conseiller IA, carrousel de filières recommandées + fiche modale).
- Implémentation complète du **Chat Conseiller IA (`V1-MOB-04`)** (`ChatRepository` streaming SSE `/ask-stream/`, décodage erreurs flux `429`/`502`, bulles élève/IA, bandeau `EF-23` / détresse, puces de suggestion, feuille modale des citations RAG vérifiées).
- 20 tests unitaires & widgets verts dont QA `360×640` à `1.3x`.

### Fixed — 2026-12-09 (`MOB-ERR-002` — Négociation `Accept` SSE sur `/ask-stream/`)
- Mise à jour de l'en-tête `Accept` vers `text/event-stream, application/json` dans `ChatRepository.askStream()` en complément du correctif backend `ERR-003` (`EventStreamRenderer`).

### Added — 2026-12-09 (Jalons M5/M6/M7 — `V1-MOB-05`, `V1-MOB-06`, `V1-MOB-07` : Mobile V1 100 %)
- **`V1-MOB-05` (Débouchés & Hors-ligne `EF-18`)** : `ExploreRepository` + `ExploreScreen` (onglets Filières / Métiers / Écoles neutres, recherche, filtres zones, fiches modales et repli cache local `EF-18` avec bandeau hors-ligne).
- **`V1-MOB-06` (Dossiers, Mineurs `EF-16` & Guides `EF-17`)** : `DossiersRepository` + `DossiersScreen` (suivi des demandes, confirmation d'inscription, feuille de création avec consentement élève + accord parental e-mail obligatoire pour mineur, lecteur de guides hors-ligne).
- **`V1-MOB-07` (Profil évolutif & `EF-15`)** : `ProfileRepository` + `ProfileScreen` (carte identité, édition complète en bottom sheet, historique RIASEC cliquable, snapshots annuels `EF-15`, déconnexion sécurisée).
- Validation complète : `flutter analyze` (`No issues found!`) et `flutter test` (`27 passed`) incluant QA `360×640` à `textScaler 1.3x`.

### Added & Changed — 2026-12-10 (Identité visuelle TchadElan & Date de naissance `EF-16`)
- **Logos & Icône lanceur** : optimisation des visuels `mobile/logo/` vers `assets/images/icon_tchadelan.png` (42 Ko) et `logo_tchadelan.png` (67 Ko), remplacement des icônes de lancement Android (`mipmap-*`) et iOS (`AppIcon.appiconset`), et intégration dans `_SplashScreen`, `AuthLandingScreen`, `HomeScreen` AppBar et `ChatScreen`.
- **UX Date de naissance / Âge (`HorizonBirthDateField`)** : sélecteur Apple-style avec calcul temps réel mineur/majeur intégré dans `ProfileScreen` (affichage + édition), `OnboardingProfileScreen` et directement inline dans la feuille de création de contact (`DossiersScreen` : `PATCH /api/v1/me/profile/` automatique avant `POST /api/v1/contacts/` pour lever le blocage `birth_date_required`).
- Validation complète après modifications (`flutter analyze`, `flutter test` et `flutter build apk --debug`).

### Changed — 2026-12-10 (Refonte UI complète v3.0 — Abandon de Stitch, 100 % Apple HIG × Logo TchadÉlan)
- **Design System v3.0 (`HorizonColors` / `HorizonTheme`)** : nouvelle palette extraite du logo officiel (`#0B1F44` Midnight Ink, `#F59E0B`/`#F7A51C` Élan Gold, `#E13542` Crimson Spark, `#F6F7FA` Porcelain Canvas), champs doux sans bordure au repos (`surfaceLow`) et typographie éditoriale.
- **Nouvelles primitives Apple HIG** : `HorizonSegmentedControl`, `HorizonGroupedSection` / `HorizonGroupedRow`, `HorizonSheetHeader`, `HorizonSimpleMarkdown` (rendu propre du Markdown IA & Guides `EF-17` sans dépendance externe) et refonte `HorizonBottomNav`.
- **Reconstruction complète de tous les écrans** : `_SplashScreen`, `AuthLandingScreen` (lancement lumineux autour du logo), `LoginScreen`, `RegisterScreen`, `OnboardingProfileScreen`, `OrientationTestScreen` / `OrientationResultScreen`, `HomeScreen` (grille Bento + carte Spotlight Midnight Ink), `ChatScreen` (Markdown propre, accueil épuré), `ExploreScreen`, `DossiersScreen` et `ProfileScreen` (listes groupées façon Réglages iOS).

### Changed — 2026-12-10 (Épuration Apple Cupertino pure — Zéro tic visuel IA)
- Suppression totale des tics de génération IA : **0 dégradé** (`LinearGradient`/`RadialGradient`), **0 ombre portée** sur cartes, **0 icône étincelle** (`auto_awesome`), **0 carré pastel**, **0 emoji** (`👋`) et **0 bouton jaune criard**.
- Adoption de la toile iOS `#F2F2F7`, cartes plates `#FFFFFF`, `CupertinoIcons` monochromes, `HorizonSegmentedControl` façon `CupertinoSegmentedControl`, barres de progression `3px`, listes groupées façon *Réglages iOS* / *Apple Santé* et bulles iMessage nettes.

### Changed — 2026-12-10 (Compatibilité réveil Render Free & URL API par défaut)
- Relèvement des timeouts réseau par défaut dans [`AppConfig`](../lib/core/config/app_config.dart) (`connectTimeout: 60s`, `receiveTimeout: 65s`) pour supporter le cold-start de Render Free sans faux timeout sur smartphone.
- Définition de `https://tchadelan-api.onrender.com` comme URL API par défaut dans [`AppConfig.fromEnvironment()`](../lib/core/config/app_config.dart) pour lancer l'app directement sans `--dart-define` (tout en conservant `--dart-define=API_BASE_URL=http://127.0.0.1:8000` pour le dev local).

### Changed — 2026-12-11 (Activation e-mail par code OTP à 6 chiffres)
- Mise à jour de [`AuthRepository.verifyEmail`](../lib/features/auth/data/auth_repository.dart) (`email` + `code` à 6 chiffres) et reconstruction de [`VerifyEmailScreen`](../lib/features/auth/presentation/verify_email_screen.dart) en style Apple Cupertino épuré (saisie numérique centrée `AutofillHints.oneTimeCode`, renvoi de code, validation `360×640` à `1.3x` dans `auth_flow_test.dart`).

### Changed & Fixed — 2026-12-29 (Chantier 1 — Ajustements V1 suite au retour terrain)
- Création de [`horizon_formatters.dart`](../lib/core/utils/horizon_formatters.dart) + tests (`1 000 000 FCFA/an`, `N'Djamena`, `Terminale`, `14 décembre 2026`, fiabilité, zones, niveaux de compatibilité).
- **Accueil & Résultats (`HomeScreen`, `OrientationResultScreen`)** : remplacement des pourcentages bruts (`% Match`) par des niveaux explicites (`Très compatible`, `Compatible`, `À explorer`) et note méthodologique transparente.
- **Débouchés & Fiches (`ExploreScreen`, `explore_models.dart`)** : coûts FCFA formatés, badge de fiabilité visible dès la liste, dates françaises, statut partenaire/non-partenaire et section `SOURCES & FIABILITÉ` complète dans chaque fiche.
- **Chat IA (`ChatScreen`)** : suppression du jargon `0 PII` (`Échanges anonymes`), indicateur `CupertinoActivityIndicator` pendant la génération, bascule automatique sur `/ask/` si le flux SSE revient vide ou échoue, bouton `Réessayer` et support `replace_content`.
- **Demande de contact (`DossiersScreen`)** : aucune école présélectionnée par défaut, affichage clair `Partenaire` / `Non partenaire`, encadré listant explicitement les données transmises, et parcours parental minoritaire explicite.
- **Profil (`ProfileScreen`)** : formatage complet FCFA, `N'Djamena`, `Terminale` et dates françaises, et libellé clair `Échanges anonymes avec le Conseiller IA`.

### Changed — 2026-12-30 (`MOB-ADR-004` — Refonte complète UI Néo-Suisse Graphique v4)
- **Design System v4 (`HorizonColors`, `buildHorizonTheme`, primitives)** : toile blanc pur `#FFFFFF`, structure par filets `1px` (`#E2E6EE` / `#CBD3E1`), encre `#0C1220`, boutons compacts (`44px`, `tapTargetSize: padded`) contour fin + teinte douce (`#F4F6FA`), plein `#0B1F44` réservé à l'action critique unique, ajout de `HorizonIndexTag`.
- **Dock flottant animé (`HorizonBottomNav`)** : pilule sombre `#0C1220` détachée 5 icônes avec indicateur actif blanc animé affichant le label uniquement sur l'onglet sélectionné (`active_nav_amber_dot`), zéro débordement à `360×640` `1.3x`.
- **Refonte complète de tous les écrans** : `HomeScreen` (Bento 2 colonnes + jauge segmentée 10 blocs + cartes horizontales), `ChatScreen` (transcript éditorial à filet vertical + puces `↗` + compositeur affiné), `ExploreScreen` (annuaire architectural sans lignes Réglages), `DossiersScreen` (action compacte `+ Demande` en haut à droite, cartes à filet de statut, guides numérotés), `ProfileScreen` (grille Bento 2×2 + timeline RIASEC), `AuthLandingScreen`, `LoginScreen`, `RegisterScreen`, `VerifyEmailScreen`, `OnboardingProfileScreen`, `OrientationTestScreen` et `OrientationResultScreen`.
- **Tests & Docs** : mise à jour de `horizon_theme_test.dart`, `bottom_nav_shell_test.dart`, `DESIGN_SYSTEM.md`, `DECISIONS.md` (`MOB-ADR-004`) et `NAPKIN.md`.

### Changed & Added — 2026-12-30 (`MOB-ADR-005` — Direction C « Atelier » + Thème Clair/Sombre)
- **Thème Clair & Sombre (`HorizonPalette`, `buildHorizonLightTheme`, `buildHorizonDarkTheme`, `themeModeProvider`)** : papier ivoire `#FAF8F4` / ardoise nuit `#11161C`, titres serif (`atelierSerif`), accents cobalt/sauge/ocre, suivi automatique du réglage téléphone (`ThemeMode.system`) et sélecteur `Système / Clair / Sombre` dans `ProfileScreen`.
- **Dock Atelier & Menu modal (`HorizonBottomNav`)** : pilule `Menu` ouvrant la feuille de navigation complète vers les 5 sections + pilule d'accès direct `Conseiller IA` / `Retour au carnet`.
- **Refonte Atelier complète** : `HomeScreen` (carte `TON CARNET` + liste éditoriale `PISTES RETENUES POUR TOI`), `ChatScreen` (questions serif `TOI` + fiches `RÉPONSE VÉRIFIÉE` + `Voir les N fiches sources`), `ExploreScreen`, `DossiersScreen`, `ProfileScreen`, `Auth` et `Orientation` entièrement adaptatifs clair/sombre.
- **Épuration finale & Clair par défaut** : passage du thème par défaut à `ThemeMode.light`, retrait de toutes les formes géométriques décoratives (pastilles colorées, carrés d'icônes, boîtes autour des formulaires d'authentification) — `flutter analyze --no-pub` (`No issues found!`) et `flutter test --no-pub` (`31 passed`).
