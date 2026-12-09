import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum HorizonHapticKind { none, selection, light, medium }

/// Conteneur tactile façon Apple : compression fluide 0.975 (100ms) + retour haptique.
class HorizonPressable extends StatefulWidget {
  const HorizonPressable({
    super.key,
    required this.child,
    this.onTap,
    this.haptic = HorizonHapticKind.light,
  });

  final Widget child;
  final VoidCallback? onTap;
  final HorizonHapticKind haptic;

  @override
  State<HorizonPressable> createState() => _HorizonPressableState();
}

class _HorizonPressableState extends State<HorizonPressable> {
  bool _pressed = false;

  void _triggerHaptic() {
    switch (widget.haptic) {
      case HorizonHapticKind.none:
        return;
      case HorizonHapticKind.selection:
        HapticFeedback.selectionClick();
      case HorizonHapticKind.light:
        HapticFeedback.lightImpact();
      case HorizonHapticKind.medium:
        HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnim ? Duration.zero : const Duration(milliseconds: 100);
    final scale = (!disableAnim && _pressed && widget.onTap != null) ? 0.975 : 1.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      onTap: widget.onTap == null
          ? null
          : () {
              _triggerHaptic();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: scale,
        duration: duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
