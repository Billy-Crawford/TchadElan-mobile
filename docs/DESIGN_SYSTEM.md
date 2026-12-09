# Design System Mobile — *N'Djamena Horizon* × Apple HIG Craft

Référence autonome de l'application Flutter TchadElan.

## 1. Palette & Contraste WCAG AA
| Rôle | Token (`HorizonColors`) | Valeur |
|---|---|---|
| Fond principal | `canvas` / `surfaceLow` | `#F8F9FF` / `#EFF4FF` |
| Surface carte | `surface` | `#FFFFFF` + bord `#E8EEF8` |
| Primaire (Indigo) | `primaryDeep` / `primary` | `#00236F` / `#1E3A8A` |
| Action / Focus chaud (Ambre) | `amber` / `amberGlow` | `#F59E0B` / `#FEA619` |
| Focus champ / Lien | `focusBlue` | `#2563EB` |
| Texte principal / secondaire / neutre | `textPrimary` / `textSecondary` / `textMuted` | `#0B1C30` / `#444651` / `#757682` |
| Statut Éligible / Validé / Attente / Erreur | `success` / `info` / `warning` / `error` | `#047857` / `#1D4ED8` / `#B45309` / `#BA1A1A` |

## 2. Grille 8pt & Géométrie Concentrique
- Espacements exclusifs : `4`, `8`, `12`, `16`, `20`, `24`, `32`.
- Marge latérale écran : `16px` (`20px` pour Auth/Onboarding).
- Rayons concentriques : carte `16px` (`padding: 16px`) → encart interne / champ `12px` → bottom sheet `24px` (avec poignée `36×4px`).
- Cibles tactiles : **minimum `48 × 48 dp`** sur tous les contrôles interactifs.

## 3. Typographie & Chiffres
- Titres nets (`22px` écran, `16px` carte, `w600`/`w700`).
- **Chiffres tabulaires obligatoires** (`FontFeature.tabularFigures()`) sur coûts FCFA, scores RIASEC, progression (`3 / 18`) et quotas.

## 4. Motion & Haptics (60fps Android)
- **Appui tactile** : `HorizonPressable` (`scale 0.975`, `100ms`, `Curves.easeOutCubic`, désactivé si `disableAnimations`).
- **Transitions d'état** : `180ms–240ms`, `Curves.fastOutSlowIn` (zéro `Curves.linear`).
- **Haptique** : `selectionClick` (onglets, choix RIASEC), `lightImpact` (CTA principal), `mediumImpact` (fin de test, consentement), `heavyImpact` (erreur/suppression).
- **4 états obligatoires** sur chaque écran connecté : chargement squelette, contenu, vide constructif, erreur/hors-ligne (`EF-18`) avec bouton *Réessayer*.
