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
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  HorizonNavItem(
    label: 'Chat IA',
    icon: Icons.auto_awesome_outlined,
    activeIcon: Icons.auto_awesome_rounded,
  ),
  HorizonNavItem(
    label: 'Débouchés',
    icon: Icons.explore_outlined,
    activeIcon: Icons.explore_rounded,
  ),
  HorizonNavItem(
    label: 'Dossiers',
    icon: Icons.folder_outlined,
    activeIcon: Icons.folder_rounded,
  ),
  HorizonNavItem(
    label: 'Profil',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
  ),
];

/// Barre de navigation mobile 5 onglets (pillule tonale + point ambre actif).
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
          top: BorderSide(color: HorizonColors.cardBorder, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x120B1C30),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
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
    final color = isActive ? HorizonColors.primaryDeep : HorizonColors.textMuted;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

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
              AnimatedContainer(
                duration: disableAnim
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? HorizonColors.surfaceLow : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(
                  isActive ? item.activeIcon : item.icon,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedContainer(
                key: isActive ? const Key('active_nav_amber_dot') : null,
                duration: disableAnim
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: isActive ? 6 : 0,
                height: 4,
                decoration: BoxDecoration(
                  color: isActive ? HorizonColors.amberGlow : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 10.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
