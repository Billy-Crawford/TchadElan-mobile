# Design System Mobile — Apple Cupertino × TchadÉlan

Référence autonome de l'application Flutter TchadElan, conçue sans aucun tic visuel IA (zéro dégradé, zéro ombre portée décorative, zéro carré pastel, zéro emoji, zéro puce superflue).

## 1. Discipline Monochrome 95 %
| Rôle | Token (`HorizonColors`) | Valeur |
|---|---|---|
| Fond groupé iOS | `canvas` | `#F2F2F7` |
| Surface plate pure | `surface` | `#FFFFFF` (0 ombre portée) |
| Champ / piste douce | `surfaceLow` / `surfaceContainer` | `#EBEBF0` / `#E5E5EA` |
| Filets séparateurs | `cardBorder` (`0.5px`) | `#E5E5EA` |
| Encre marque TchadÉlan | `primary` / `primaryDeep` | `#0B1F44` / `#071630` |
| Micro-accent unique | `amberGlow` (`4px` dot actif nav) | `#F59E0B` |
| Texte principal / secondaire / neutre | `textPrimary` / `textSecondary` / `textMuted` | `#111827` / `#6C6C70` / `#8E8E93` |
| Destructif / Erreur | `crimson` / `errorFg` | `#DC2626` |

## 2. Composants Natifs iOS & Icônes
- **Icônes** : exclusivement `CupertinoIcons` monochromes (zéro icône étincelle, zéro boîte colorée derrière les icônes).
- **Listes groupées** : `HorizonGroupedSection` / `HorizonGroupedRow` façon *Réglages iOS* (#FFFFFF plat sur #F2F2F7, séparateurs `0.5px` indentés).
- **Onglets segmentés** : `HorizonSegmentedControl` fidèle à `CupertinoSegmentedControl`.
- **Boutons** : bouton principal plat `#0B1F44` (`radius: 12`, `minHeight: 50`), secondaire texte sobre `#0B1F44`.
- **Cibles tactiles** : **minimum `48 × 48 dp`**.

## 3. Typographie & Chiffres
- Titres nets (`26px` Large Title `w700`, `16px` titre `w600`).
- **Chiffres tabulaires obligatoires** (`FontFeature.tabularFigures()`) sur coûts FCFA, scores RIASEC, pourcentages, âges et quotas.

## 4. Motion & Haptics (60fps Android)
- `HorizonPressable` (`scale 0.975`, `100ms`, `Curves.easeOutCubic`, désactivé si `disableAnimations`).
- `HapticFeedback` natif (`selectionClick`, `lightImpact`, `mediumImpact`, `heavyImpact`).
- **4 états obligatoires** sur chaque écran connecté : chargement squelette, contenu, vide constructif, erreur/hors-ligne (`EF-18`).
