# Journal des Erreurs & Incidents — TchadElan Mobile

Tout bug Flutter, souci Gradle/Android, erreur réseau ou régression UI doit être documenté ici afin de ne jamais le reproduire.

## Gabarit d'entrée
```markdown
### MOB-ERR-XXX — Titre court (YYYY-MM-DD)
- **Zone** : `lib/...` | `android/...` | `ios/...` | `test/...`
- **Symptôme** : message d'erreur exact / comportement constaté sur appareil
- **Cause racine** : origine technique identifiée
- **Correctif** : modification appliquée
- **Non-régression** : test unitaire/widget ou commande vérifiée
```

---

## Entrées enregistrées

### MOB-ERR-001 — Échec Gradle 8.14 `What went wrong: 25.0.4.1` au lancement sur Samsung Note 9 (2026-12-09)
- **Zone** : `android/` / outillage JDK local
- **Symptôme** : `flutter run` échoue lors de `assembleDebug` avec `* What went wrong: 25.0.4.1`.
- **Cause racine** : Flutter utilisait par défaut le JBR embarqué dans Android Studio (`OpenJDK 25.0.4.1`), incompatible avec Gradle `8.14`.
- **Correctif** : configuration globale de Flutter sur OpenJDK 21 (`flutter config --jdk-dir /Library/Java/JavaVirtualMachines/openjdk-21.jdk/Contents/Home`).
- **Non-régression** : `flutter build apk --debug` réussi (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

### MOB-ERR-002 — Rejet HTTP 406 « L'en-tête Accept n'a pas pu être satisfaite » sur Chat IA SSE (2026-12-09)
- **Zone** : `lib/features/chat/data/chat_repository.dart` (et `backend/apps/chat/views.py`, `ERR-003`)
- **Symptôme** : lors de l'envoi d'une question dans `ChatScreen`, le backend DRF renvoyait HTTP `406 Not Acceptable`.
- **Cause racine** : `ChatAskStreamView` n'avait pas de renderer `text/event-stream` face à `Accept: text/event-stream`.
- **Correctif** : ajout côté backend de `EventStreamRenderer` (`text/event-stream`) + `JSONRenderer`, et côté Flutter de `Accept: text/event-stream, application/json`.
- **Non-régression** : `test_ask_stream_accepts_text_event_stream_header_and_429_json` côté backend + `chat_screen_test.dart` & `flutter test` côté mobile.
