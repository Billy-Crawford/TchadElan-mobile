import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

/// Carte Apple plate : contraste net #FFFFFF sur #F2F2F7 + filet 0.5px sans ombre portée.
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
        ? HorizonColors.primary
        : HorizonColors.cardBorder;

    return Container(
      decoration: BoxDecoration(
        color: tonal ? HorizonColors.surfaceLow : HorizonColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: highlightBorder ? 1.2 : 0.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
