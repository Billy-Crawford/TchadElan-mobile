import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/theme/horizon_colors.dart';
import 'package:tchadelan_mobile/core/theme/horizon_theme.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_bottom_nav.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_pressable.dart';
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

  testWidgets('HorizonPressable handles tap cleanly under reduced motion', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: buildHorizonTheme(),
          home: Scaffold(
            body: HorizonPressable(
              haptic: HorizonHapticKind.none,
              onTap: () => tapped = true,
              child: const SizedBox(width: 120, height: 48, child: Text('Action')),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('HorizonBottomNav has zero overflow at 360x640 with 1.3x textScaler',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var selected = 0;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
        child: MaterialApp(
          theme: buildHorizonTheme(),
          home: Scaffold(
            bottomNavigationBar: HorizonBottomNav(
              currentIndex: 0,
              onTap: (idx) => selected = idx,
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('nav_tab_2')));
    await tester.pumpAndSettle();
    expect(selected, 2);
  });
}
