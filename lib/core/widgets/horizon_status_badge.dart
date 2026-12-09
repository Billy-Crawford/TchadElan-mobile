import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

enum HorizonStatusKind { eligible, pending, validated }

/// Pastille de statut avec point indicateur 6px conforme à docs/DESIGN.md.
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
    final (fg, bg) = switch (kind) {
      HorizonStatusKind.eligible => (HorizonColors.successFg, HorizonColors.successBg),
      HorizonStatusKind.pending => (HorizonColors.warningFg, HorizonColors.warningBg),
      HorizonStatusKind.validated => (HorizonColors.infoFg, HorizonColors.infoBg),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
