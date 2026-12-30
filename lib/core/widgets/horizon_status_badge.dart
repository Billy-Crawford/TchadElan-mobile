import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

enum HorizonStatusKind { eligible, pending, validated }

/// Étiquette de statut Atelier adaptative (point de couleur + bordure fine 1px).
class HorizonStatusBadge extends StatelessWidget {
  const HorizonStatusBadge({
    super.key,
    required this.label,
    required this.kind,
  });

  final String label;
  final HorizonStatusKind kind;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (dotColor, bg, border) = switch (kind) {
      HorizonStatusKind.eligible => (p.sage, p.surfaceSubtle, p.line),
      HorizonStatusKind.pending => (p.ochre, p.warningBg, p.ochre.withValues(alpha: 0.35)),
      HorizonStatusKind.validated => (p.cobalt, p.surfaceSubtle, p.line),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.ink,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
