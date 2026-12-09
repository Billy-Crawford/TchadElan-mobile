import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/theme/horizon_colors.dart';
import 'package:tchadelan_mobile/core/theme/horizon_theme.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_status_badge.dart';

void main() {
  test('buildHorizonTheme enforces N Djamena Horizon palette and 48px touch targets', () {
    final theme = buildHorizonTheme();

    expect(theme.scaffoldBackgroundColor, HorizonColors.canvas);
    expect(theme.colorScheme.primary, HorizonColors.primary);
    expect(theme.colorScheme.secondary, HorizonColors.amber);
    expect(theme.colorScheme.onSurface, HorizonColors.textPrimary);

    final minBtnSize = theme.elevatedButtonTheme.style?.minimumSize?.resolve({});
    expect(minBtnSize, isNotNull);
    expect(minBtnSize!.height, greaterThanOrEqualTo(48));
  });

  testWidgets('HorizonStatusBadge renders label cleanly', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildHorizonTheme(),
        home: const Scaffold(
          body: HorizonStatusBadge(
            label: 'Éligible Tchad',
            kind: HorizonStatusKind.eligible,
          ),
        ),
      ),
    );

    expect(find.text('Éligible Tchad'), findsOneWidget);
  });
}
