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

/// Contrôle segmenté façon iOS (piste douce + pilule blanche active + haptique).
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
    final disableAnim = MediaQuery.disableAnimationsOf(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE9EDF5),
        borderRadius: BorderRadius.circular(14),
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
                child: AnimatedContainer(
                  duration: disableAnim
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  curve: Curves.fastOutSlowIn,
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  decoration: BoxDecoration(
                    color: seg.value == selectedValue
                        ? HorizonColors.surface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: seg.value == selectedValue
                        ? const [
                            BoxShadow(
                              color: Color(0x120B1F44),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    seg.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: seg.value == selectedValue
                          ? HorizonColors.primary
                          : HorizonColors.textSecondary,
                      fontSize: 13,
                      fontWeight: seg.value == selectedValue
                          ? FontWeight.w700
                          : FontWeight.w600,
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
