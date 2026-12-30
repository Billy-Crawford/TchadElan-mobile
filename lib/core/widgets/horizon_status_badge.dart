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
    final (fg, bg, border) = switch (kind) {
      HorizonStatusKind.eligible => (p.sage, p.surfaceSubtle, p.line),
      HorizonStatusKind.pending => (p.warningFg, p.warningBg, p.ochre.withValues(alpha: 0.35)),
      HorizonStatusKind.validated => (p.muted, p.surfaceSubtle, p.line),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: fg,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
    );
  }
}
