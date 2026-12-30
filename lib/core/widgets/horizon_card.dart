import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

/// Carte Direction C — Atelier : surface papier/ardoise nette, filet fin 1px, zéro ombre.
class HorizonCard extends StatelessWidget {
  const HorizonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.highlightBorder = false,
    this.tonal = false,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlightBorder;
  final bool tonal;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final resolvedBorderColor =
        borderColor ?? (highlightBorder ? p.cobalt : p.line);
    final resolvedBg =
        backgroundColor ?? (tonal ? p.surfaceSubtle : p.surface);

    return Container(
      decoration: BoxDecoration(
        color: resolvedBg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: resolvedBorderColor,
          width: highlightBorder ? 1.4 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Étiquette éditoriale espacée Atelier (ex. `01 · ORIENTATION`).
class HorizonIndexTag extends StatelessWidget {
  const HorizonIndexTag({
    super.key,
    required this.index,
    required this.label,
    this.accentDot = false,
  });

  final String index;
  final String label;
  final bool accentDot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (accentDot) ...[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: p.ochre,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            '$index · $label',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.muted,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
