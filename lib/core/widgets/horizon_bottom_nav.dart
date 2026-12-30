import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/horizon_colors.dart';
import 'horizon_sheet_header.dart';

class HorizonNavItem {
  const HorizonNavItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final IconData activeIcon;
}

const horizonNavItems = <HorizonNavItem>[
  HorizonNavItem(
    label: 'Accueil',
    subtitle: 'Mon carnet & pistes recommandées',
    icon: CupertinoIcons.house,
    activeIcon: CupertinoIcons.house_fill,
  ),
  HorizonNavItem(
    label: 'Chat IA',
    subtitle: 'Conseiller d’orientation sourcé',
    icon: CupertinoIcons.chat_bubble_2,
    activeIcon: CupertinoIcons.chat_bubble_2_fill,
  ),
  HorizonNavItem(
    label: 'Débouchés',
    subtitle: 'Filières, métiers & annuaire neutre',
    icon: CupertinoIcons.compass,
    activeIcon: CupertinoIcons.compass_fill,
  ),
  HorizonNavItem(
    label: 'Dossiers',
    subtitle: 'Demandes de contact & guides',
    icon: CupertinoIcons.folder,
    activeIcon: CupertinoIcons.folder_fill,
  ),
  HorizonNavItem(
    label: 'Profil',
    subtitle: 'Parcours scolaire, RIASEC & thème',
    icon: CupertinoIcons.person,
    activeIcon: CupertinoIcons.person_fill,
  ),
];

/// Dock Direction C — Atelier : bouton Menu (ouvre la feuille de navigation complète)
/// + pilule d'accès direct au Conseiller IA (ou Retour au carnet depuis le Chat).
class HorizonBottomNav extends StatelessWidget {
  const HorizonBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  Future<void> _openNavigationMenu(BuildContext context) async {
    HapticFeedback.selectionClick();
    final p = context.palette;

    final selected = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        final mp = ctx.palette;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const HorizonSheetHeader(
                  title: 'Navigation',
                  subtitle: 'Choisis une section de ton carnet TchadElan',
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < horizonNavItems.length; i++) ...[
                  _AtelierMenuRow(
                    key: Key('nav_tab_$i'),
                    item: horizonNavItems[i],
                    index: i,
                    isActive: i == currentIndex,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(ctx).pop(i);
                    },
                  ),
                  if (i < horizonNavItems.length - 1)
                    Divider(height: 1, thickness: 1, color: mp.line),
                ],
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      onTap(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final inChat = currentIndex == 1;
    final primaryPillBg = inChat ? p.sage : p.ink;
    final primaryPillFg = inChat
        ? (p.isDark ? const Color(0xFF0A1410) : Colors.white)
        : p.bg;

    return ColoredBox(
      color: p.bg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Semantics(
                label: 'Ouvrir le menu de navigation',
                button: true,
                child: Material(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    key: const Key('atelier_menu_button'),
                    onTap: () => _openNavigationMenu(context),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: p.lineStrong, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.grid_view_rounded, size: 18, color: p.ink),
                          const SizedBox(width: 7),
                          Text(
                            'Menu',
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            key: const Key('active_nav_amber_dot'),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: p.ochre,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  label: inChat ? 'Retour au carnet' : 'Ouvrir le Conseiller IA',
                  button: true,
                  child: Material(
                    color: primaryPillBg,
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      key: const Key('atelier_chat_toggle_button'),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onTap(inChat ? 0 : 1);
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              inChat
                                  ? Icons.home_outlined
                                  : Icons.chat_bubble_outline_rounded,
                              size: 17,
                              color: primaryPillFg,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                inChat ? 'Retour au carnet' : 'Conseiller IA',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: primaryPillFg,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AtelierMenuRow extends StatelessWidget {
  const _AtelierMenuRow({
    super.key,
    required this.item,
    required this.index,
    required this.isActive,
    required this.onTap,
  });

  final HorizonNavItem item;
  final int index;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Material(
      color: isActive ? p.surfaceSubtle : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isActive ? p.ink : p.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isActive ? p.ink : p.line,
                    width: 1,
                  ),
                ),
                child: Icon(
                  isActive ? item.activeIcon : item.icon,
                  size: 18,
                  color: isActive ? p.bg : p.ink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: atelierSerif(
                        color: p.ink,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: p.cobalt.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Actif',
                    style: TextStyle(
                      color: p.cobalt,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                Icon(Icons.north_east_rounded, size: 15, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}
