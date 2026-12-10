import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/horizon_colors.dart';

class HorizonNavItem {
  const HorizonNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const horizonNavItems = <HorizonNavItem>[
  HorizonNavItem(
    label: 'Accueil',
    icon: CupertinoIcons.house,
    activeIcon: CupertinoIcons.house_fill,
  ),
  HorizonNavItem(
    label: 'Chat IA',
    icon: CupertinoIcons.chat_bubble_2,
    activeIcon: CupertinoIcons.chat_bubble_2_fill,
  ),
  HorizonNavItem(
    label: 'Débouchés',
    icon: CupertinoIcons.compass,
    activeIcon: CupertinoIcons.compass_fill,
  ),
  HorizonNavItem(
    label: 'Dossiers',
    icon: CupertinoIcons.folder,
    activeIcon: CupertinoIcons.folder_fill,
  ),
  HorizonNavItem(
    label: 'Profil',
    icon: CupertinoIcons.person,
    activeIcon: CupertinoIcons.person_fill,
  ),
];

/// Barre d'onglets iOS pure (CupertinoIcons + filet 0.5px + zéro pilule décorative).
class HorizonBottomNav extends StatelessWidget {
  const HorizonBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: HorizonColors.surface,
        border: Border(
          top: BorderSide(color: HorizonColors.cardBorder, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              for (var i = 0; i < horizonNavItems.length; i++)
                _NavTabButton(
                  key: Key('nav_tab_$i'),
                  item: horizonNavItems[i],
                  isActive: i == currentIndex,
                  onTap: () => onTap(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    super.key,
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final HorizonNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? HorizonColors.primary : HorizonColors.textMuted;

    return Expanded(
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isActive ? item.activeIcon : item.icon,
                color: color,
                size: 22,
              ),
              const SizedBox(height: 2),
              if (isActive)
                Container(
                  key: const Key('active_nav_amber_dot'),
                  width: 4,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 1),
                  decoration: const BoxDecoration(
                    color: HorizonColors.amberGlow,
                    shape: BoxShape.circle,
                  ),
                )
              else
                const SizedBox(height: 5),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  letterSpacing: -0.1,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
