# Design System Mobile v3.0 — TchadÉlan × Apple HIG Craft

Référence autonome de l'application Flutter TchadElan (remplace intégralement l'inspiration Stitch).

## 1. Palette Officielle (ADN du Logo TchadÉlan) & Contraste WCAG AA
| Rôle | Token (`HorizonColors`) | Valeur |
|---|---|---|
| Fond porcelaine principal | `canvas` / `surfaceLow` | `#F6F7FA` / `#EEF1F6` |
| Surface pure carte / liste groupée | `surface` | `#FFFFFF` + trait fin `#E6EAF2` |
| Primaire (Midnight Ink — Logo) | `primaryDeep` / `primary` | `#071630` / `#0B1F44` |
| Accent chaud (Élan Gold — Logo) | `amber` / `amberGlow` | `#F59E0B` / `#F7A51C` |
| Étincelle destructive (Crimson Spark) | `crimson` / `crimsonSoft` | `#E13542` / `#FDECEE` |
| Texte principal / secondaire / neutre | `textPrimary` / `textSecondary` / `textMuted` | `#0B1528` / `#4B5568` / `#6B7280` |
| Statuts | `success` / `info` / `warning` / `error` | `#047857` / `#1E40AF` / `#B45309` / `#C81E2B` |

## 2. Primitives Apple HIG & Rythme 8pt
- Espacements exclusifs : `4`, `8`, `12`, `16`, `20`, `24`, `32`.
- Composants natifs : `HorizonCard` (squircles continus), `HorizonSegmentedControl` (piste `#E9EDF5` + pilule blanche), `HorizonGroupedSection` / `HorizonGroupedRow` (listes façon Réglages iOS avec séparateurs indentés), `HorizonSheetHeader` (poignée `36×4px` + titre éditorial), `HorizonSimpleMarkdown` (rendu Markdown propre sans dépendance), `HorizonBirthDateField`.
- Champs de saisie : remplissage doux `surfaceLow` sans bordure au repos (`radius: 14`), anneau `primary` au focus.
- Cibles tactiles : **minimum `48 × 48 dp`** sur tous les contrôles interactifs.

## 3. Typographie & Chiffres
- Titres éditoriaux nets (`25px` écran `w800`, `16.5px` carte `w700`).
- **Chiffres tabulaires obligatoires** (`FontFeature.tabularFigures()`) sur coûts FCFA, scores RIASEC, pourcentages, âges et quotas.

## 4. Motion & Haptics (60fps Android)
- **Appui tactile** : `HorizonPressable` (`scale 0.975`, `100ms`, `Curves.easeOutCubic`, désactivé si `disableAnimations`).
- **Transitions d'état** : `180ms–220ms`, `Curves.fastOutSlowIn` (zéro `Curves.linear`, zéro `BackdropFilter` lourd sur listes).
- **Haptique** : `selectionClick` (onglets, segments, choix RIASEC), `lightImpact` (CTA principal), `mediumImpact` (fin de test, consentement), `heavyImpact` (erreur/suppression).
- **4 états obligatoires** sur chaque écran connecté : chargement squelette, contenu, vide constructif, erreur/hors-ligne (`EF-18`) avec bouton *Réessayer*.
