import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

/// Surface carte Niveau 1/2 (squircles continus + élévation teintée indigo).
class HorizonCard extends StatelessWidget {
  const HorizonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.highlightBorder = false,
    this.tonal = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlightBorder;
  final bool tonal;

  @override
  Widget build(BuildContext context) {
    final borderColor = highlightBorder
        ? HorizonColors.primary.withValues(alpha: 0.24)
        : (tonal ? HorizonColors.surfaceContainer : HorizonColors.cardBorder);

    return Container(
      decoration: ShapeDecoration(
        color: tonal ? HorizonColors.surfaceLow : HorizonColors.surface,
        shape: ContinuousRectangleBorder(
          borderRadius: BorderRadius.circular(32),
          side: BorderSide(color: borderColor, width: 1),
        ),
        shadows: tonal
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0D1E3A8A),
                  blurRadius: 16,
                  offset: Offset(0, 5),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
