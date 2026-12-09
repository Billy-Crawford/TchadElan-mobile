import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

/// Surface carte Niveau 1 du design system N'Djamena Horizon.
class HorizonCard extends StatelessWidget {
  const HorizonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.highlightBorder = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlightBorder;

  @override
  Widget build(BuildContext context) {
    final borderColor = highlightBorder
        ? HorizonColors.primary.withValues(alpha: 0.25)
        : HorizonColors.cardBorder;

    return Container(
      decoration: BoxDecoration(
        color: HorizonColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A1E293B),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
