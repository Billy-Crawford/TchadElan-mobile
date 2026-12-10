import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/horizon_colors.dart';

/// Section Inset Grouped façon Réglages iOS (fond #FFFFFF plat sur toile #F2F2F7, zéro ombre).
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
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 7),
            child: Row(
              children: [
                if (title != null)
                  Expanded(
                    child: Text(
                      title!.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: HorizonColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ?trailing,
              ],
            ),
          ),
        ],
        Container(
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(12),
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

/// Ligne sobre à l'intérieur d'une [HorizonGroupedSection] (icône monochrome, zéro carré pastel).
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
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            if (hasIcon) ...[
              Icon(
                leadingIcon,
                size: 20,
                color: iconColor ??
                    (destructive ? HorizonColors.crimson : HorizonColors.primary),
              ),
              const SizedBox(width: 14),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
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
              const SizedBox(width: 6),
              const Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: Color(0xFFC7C7CC),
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
            thickness: 0.5,
            indent: hasIcon ? 50 : 16,
            color: HorizonColors.cardBorder,
          ),
      ],
    );
  }
}
