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

/// Contrôle segmenté fidèle à CupertinoSegmentedControl (piste #E3E3E8 + onglet blanc net).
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
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE3E3E8),
        borderRadius: BorderRadius.circular(10),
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
                  constraints: const BoxConstraints(minHeight: 42),
                  child: AnimatedContainer(
                    duration: disableAnim
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.fastOutSlowIn,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      color: seg.value == selectedValue
                          ? HorizonColors.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(7),
                      boxShadow: seg.value == selectedValue
                          ? const [
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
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
                            ? HorizonColors.textPrimary
                            : HorizonColors.textSecondary,
                        fontSize: 13,
                        letterSpacing: -0.1,
                        fontWeight: seg.value == selectedValue
                            ? FontWeight.w600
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
