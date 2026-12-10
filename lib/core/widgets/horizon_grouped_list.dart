import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/horizon_colors.dart';

/// Section de liste groupée façon Réglages iOS (surface pure + séparateurs indentés).
class HorizonGroupedSection extends StatelessWidget {
  const HorizonGroupedSection({
    super.key,
    this.title,
    this.trailing,
    required this.children,
  });

  final String? title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null || trailing != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              children: [
                if (title != null)
                  Expanded(
                    child: Text(
                      title!.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HorizonColors.textMuted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ?trailing,
              ],
            ),
          ),
        ],
        Container(
          decoration: ShapeDecoration(
            color: HorizonColors.surface,
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.circular(36),
              side: const BorderSide(color: HorizonColors.cardBorder, width: 1),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x070B1F44),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// Ligne interactive ou informative à l'intérieur d'une [HorizonGroupedSection].
class HorizonGroupedRow extends StatelessWidget {
  const HorizonGroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.iconBg,
    this.iconColor,
    this.trailing,
    this.showChevron = false,
    this.showDivider = true,
    this.destructive = false,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Color? iconBg;
  final Color? iconColor;
  final Widget? trailing;
  final bool showChevron;
  final bool showDivider;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor =
        destructive ? HorizonColors.crimson : HorizonColors.textPrimary;
    final hasIcon = leadingIcon != null;

    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (hasIcon) ...[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg ??
                      (destructive
                          ? HorizonColors.crimsonSoft
                          : HorizonColors.surfaceLow),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  leadingIcon,
                  size: 17,
                  color: iconColor ??
                      (destructive ? HorizonColors.crimson : HorizonColors.primary),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: HorizonColors.textSecondary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
            if (showChevron) ...[
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: HorizonColors.textMuted,
              ),
            ],
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onTap != null)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onTap!();
              },
              child: content,
            ),
          )
        else
          content,
        if (showDivider)
          Divider(
            height: 0.5,
            thickness: 0.6,
            indent: hasIcon ? 60 : 16,
            color: HorizonColors.cardBorder,
          ),
      ],
    );
  }
}
