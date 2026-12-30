# Design System Mobile — Direction C « Atelier » (Clair & Sombre)

Référence autonome de l'application Flutter TchadElan, validée sur planche visuelle : style éditorial serif tactile inspiré d'un carnet papier, avec support complet **Clair / Sombre / Système** (`ThemeMode` persisté localement).

## 1. Palette adaptative (`HorizonPalette` via `context.palette`)
| Rôle | Clair (Papier ivoire) | Sombre (Ardoise nuit) |
|---|---|---|
| Fond principal (`bg`) | `#FAF8F4` | `#11161C` |
| Surface carte (`surface`) | `#FFFFFF` | `#19212A` |
| Surface douce (`surfaceSubtle`) | `#F2EEE6` | `#202A36` |
| Encre texte (`ink`) | `#14181F` | `#F3F4F6` |
| Texte secondaire (`muted`) | `#5D6673` | `#93A1B2` |
| Filet `1px` (`line` / `lineStrong`) | `#E5DFD3` / `#D4CCB9` | `#283340` / `#384657` |
| Accent Cobalt (`cobalt`) | `#1D4ED8` | `#60A5FA` |
| Accent Sauge (`sage`) | `#2F6F5E` | `#4ADE80` |
| Accent Ocre (`ochre`) | `#B45309` | `#FBBF24` |

## 2. Navigation Atelier (`HorizonBottomNav`)
- **Zéro barre classique à 5 onglets** :
  - À gauche : pilule **`Menu`** (`Key('atelier_menu_button')`) ouvrant une feuille modale éditoriale listant les 5 sections (`Accueil`, `Chat IA`, `Débouchés`, `Dossiers`, `Profil`) avec état actif.
  - À droite : pilule directe **`Conseiller IA`** (`Key('atelier_chat_toggle_button')`), qui devient **`Retour au carnet`** (accent sauge) dans le Chat.

## 3. Typographie, Boutons & Thème
- **Titres éditoriaux Serif (`atelierSerif`)** : `Georgia` sur Apple, `serif` (Noto Serif natif) sur Android — 0 Ko de police embarquée.
- **Boutons compacts (`44px`, `tapTargetSize: padded`, `radius: 22`)** : bouton principal encre pleine (`p.ink` / `p.bg`), secondaire bordé (`p.surface` + `1px p.lineStrong`).
- **Sélecteur d'apparence (`themeModeProvider`)** : mode **Clair par défaut** (`ThemeMode.light`), bascule vers `Sombre` ou `Système` dans `ProfileScreen`.
- **Zéro forme décorative IA** : pas de pastilles colorées, pas de carrés d'icônes, pas de formulaires d'authentification enfermés dans des boîtes.
