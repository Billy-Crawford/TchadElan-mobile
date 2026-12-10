import 'package:flutter/material.dart';

import '../theme/horizon_colors.dart';

/// Moteur Markdown léger sans dépendance externe (titres, gras **texte**, listes à puces).
class HorizonSimpleMarkdown extends StatelessWidget {
  const HorizonSimpleMarkdown({
    super.key,
    required this.data,
    this.textColor = HorizonColors.textPrimary,
    this.fontSize = 14.5,
  });

  final String data;
  final Color textColor;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final normalized = data.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) {
      return const SizedBox.shrink();
    }

    final lines = normalized.split('\n');
    final blocks = <Widget>[];
    final paragraphBuffer = <String>[];

    void flushParagraph() {
      if (paragraphBuffer.isEmpty) return;
      final text = paragraphBuffer.join(' ').trim();
      paragraphBuffer.clear();
      if (text.isNotEmpty) {
        blocks.add(_RichLine(text: text, color: textColor, fontSize: fontSize));
        blocks.add(const SizedBox(height: 8));
      }
    }

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        flushParagraph();
        continue;
      }

      if (line.startsWith('### ') || line.startsWith('## ')) {
        flushParagraph();
        final heading = line.replaceFirst(RegExp(r'^#{2,3}\s+'), '');
        blocks.add(
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 6),
            child: Text(
              heading,
              style: TextStyle(
                color: textColor,
                fontSize: fontSize + 1.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.25,
                height: 1.28,
              ),
            ),
          ),
        );
        continue;
      }

      final bulletMatch = RegExp(r'^([-*•]|\d+\.)\s+(.*)$').firstMatch(line);
      if (bulletMatch != null) {
        flushParagraph();
        final markerRaw = bulletMatch.group(1)!;
        final body = bulletMatch.group(2)!;
        final marker = RegExp(r'^\d+\.$').hasMatch(markerRaw) ? markerRaw : '•';

        blocks.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: marker == '•' ? 14 : 22,
                  child: Text(
                    marker,
                    style: TextStyle(
                      color: HorizonColors.textSecondary,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                ),
                Expanded(
                  child: _RichLine(
                    text: body,
                    color: textColor,
                    fontSize: fontSize,
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      paragraphBuffer.add(line);
    }

    flushParagraph();
    if (blocks.isNotEmpty && blocks.last is SizedBox) {
      blocks.removeLast();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: blocks,
    );
  }
}

class _RichLine extends StatelessWidget {
  const _RichLine({
    required this.text,
    required this.color,
    required this.fontSize,
  });

  final String text;
  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      color: color,
      fontSize: fontSize,
      height: 1.48,
      fontWeight: FontWeight.w400,
    );
    final spans = _parseInline(text, baseStyle);
    return Text.rich(TextSpan(children: spans));
  }

  List<InlineSpan> _parseInline(String input, TextStyle baseStyle) {
    final spans = <InlineSpan>[];
    final tokenRegex = RegExp(r'(\*\*[^*]+\*\*|\*[^*]+\*)');
    var start = 0;

    for (final match in tokenRegex.allMatches(input)) {
      if (match.start > start) {
        spans.add(TextSpan(text: input.substring(start, match.start), style: baseStyle));
      }
      final token = match.group(0)!;
      if (token.startsWith('**') && token.endsWith('**') && token.length > 4) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: baseStyle.copyWith(fontWeight: FontWeight.w700),
          ),
        );
      } else if (token.startsWith('*') && token.endsWith('*') && token.length > 2) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else {
        spans.add(TextSpan(text: token, style: baseStyle));
      }
      start = match.end;
    }

    if (start < input.length) {
      spans.add(TextSpan(text: input.substring(start), style: baseStyle));
    }
    return spans;
  }
}
