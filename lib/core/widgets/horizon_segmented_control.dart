import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/horizon_colors.dart';

class HorizonSegment<T> {
  const HorizonSegment({
    required this.value,
    required this.label,
    this.itemKey,
  });

  final T value;
  final String label;
  final Key? itemKey;
}

/// Sélecteur segmenté Atelier (adaptatif clair / sombre, zéro ombre portée).
class HorizonSegmentedControl<T> extends StatelessWidget {
  const HorizonSegmentedControl({
    super.key,
    required this.segments,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<HorizonSegment<T>> segments;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line, width: 1),
      ),
      child: Row(
        children: [
          for (final seg in segments)
            Expanded(
              child: GestureDetector(
                key: seg.itemKey,
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (seg.value != selectedValue) {
                    HapticFeedback.selectionClick();
                    onChanged(seg.value);
                  }
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: AnimatedContainer(
                    duration: disableAnim
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      color: seg.value == selectedValue ? p.ink : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      seg.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: seg.value == selectedValue ? p.bg : p.muted,
                        fontSize: 12.5,
                        letterSpacing: -0.1,
                        fontWeight: seg.value == selectedValue
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
