import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

enum HorizonStatusKind { eligible, pending, validated }

/// Étiquette de statut sobre façon iOS (point discret + texte neutre lisible).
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
    final (dotColor, bg) = switch (kind) {
      HorizonStatusKind.eligible => (HorizonColors.emeraldBright, HorizonColors.surfaceLow),
      HorizonStatusKind.pending => (HorizonColors.amber, HorizonColors.surfaceLow),
      HorizonStatusKind.validated => (HorizonColors.primary, HorizonColors.surfaceLow),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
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
              style: const TextStyle(
                color: HorizonColors.textSecondary,
                fontSize: 12,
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
