# Napkin — Mémoire Active Mobile (< 150 lignes)

> Lire ce fichier + `mobile/docs/TASKS.md` au début de chaque session mobile. Ne jamais dépasser 150 lignes.

## 1. Identité & Environnement
- **App** : **TchadElan Mobile** (`mobile/`, dépôt autonome `https://github.com/Billy-Crawford/TchadElan-mobile.git`, branche `main`).
- **SDK** : Flutter `3.41.8` stable (`/Users/oumaroubillyn./development/flutter/bin/flutter`), Android `minSdk = 23`.
- **`MOB-ERR-001` (JDK 21)** : Gradle `8.14` rejette le JBR `25.0.4.1` d'Android Studio ; Flutter est configuré via `jdk-dir` sur OpenJDK `21.0.11`.
- **Appareil de test principal** : Samsung Galaxy Note 9 en USB (`adb reverse tcp:8000 tcp:8000` vers backend Django local).

## 2. Règles d'Architecture & Design
- **Stack (`MOB-ADR-001`)** : `flutter_riverpod` (`Notifier`/`NotifierProvider`), `go_router` (`StatefulShellRoute.indexedStack` 5 onglets), `dio` (refresh JWT auto sur `401`), `flutter_secure_storage`, `shared_preferences` (cache JSON `EF-18`).
- **Design System (`DESIGN_SYSTEM.md`, `MOB-ADR-005`)** : **Direction C « Atelier » (Clair par défaut + Sombre)** — papier ivoire `#FAF8F4` / ardoise nuit `#11161C`, titres serif (`atelierSerif`), zéro forme géométrique décorative, dock `Menu` (feuille modale 5 sections) + pilule `Conseiller IA`, sélecteur `Clair / Sombre / Système` dans `ProfileScreen` (`themeModeProvider`).
- **Contrat Backend** : `https://tchadelan-api.onrender.com` par défaut (surchargeable via `--dart-define=API_BASE_URL=http://127.0.0.1:8000`), erreurs DRF normalisées avec champ `code` via `ApiException.fromDio`.

## 3. Sécurité & Journalisation Non Négociables
1. **Zéro PII dans les logs** : toujours passer par `AppLogger` (redaction auto `password`, `token`, `email`, `phone`).
2. **Stockage JWT** : uniquement `TokenStorage` (`SecureTokenStorage`), jamais `SharedPreferences`.
3. **Mineurs & RAG** : consentement parental explicite (`EF-16`), citations + dates visibles sous chaque réponse IA.
4. **Git** : proposer les commandes `git commit`/`git push`, ne jamais les exécuter automatiquement.
5. **Raccourci « documenter »** : dès que l'utilisateur dit *« documenter »*, mettre à jour toute la paperasse (`TASKS.md`, `CHANGELOG.md`, `ERRORS.md`, `DECISIONS.md`, `NAPKIN.md`, `DESIGN_SYSTEM.md`).

## 4. État actuel & Prochaine étape
- **Mobile V1 (Direction C Atelier + Clair/Sombre)** : refonte éditoriale complète validée sur planche visuelle et par tests (dock Menu modal + pilule IA, thème adaptatif, formatters FR, compatibilité par niveaux, fiches sourcées, Chat robuste, contact neutre).
- **Prochaine étape** : Validation sur Samsung Galaxy Note 9, puis démarrage du **Web Next.js (`web/`, `V1-WEB-01`)**.
