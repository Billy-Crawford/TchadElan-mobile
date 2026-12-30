import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tchadelan_mobile/core/theme/horizon_colors.dart';
import 'package:tchadelan_mobile/core/theme/horizon_theme.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_bottom_nav.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_grouped_list.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_pressable.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_segmented_control.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_simple_markdown.dart';
import 'package:tchadelan_mobile/core/widgets/horizon_status_badge.dart';

void main() {
  test('buildHorizonLightTheme and DarkTheme enforce Atelier palette and compact 44px padded buttons', () {
    final light = buildHorizonLightTheme();
    final dark = buildHorizonDarkTheme();

    expect(light.scaffoldBackgroundColor, HorizonPalette.light.bg);
    expect(light.colorScheme.primary, HorizonPalette.light.cobalt);
    expect(light.colorScheme.secondary, HorizonPalette.light.ochre);
    expect(light.colorScheme.onSurface, HorizonPalette.light.ink);

    expect(dark.brightness, Brightness.dark);
    expect(dark.scaffoldBackgroundColor, HorizonPalette.dark.bg);
    expect(dark.colorScheme.primary, HorizonPalette.dark.cobalt);
    expect(dark.colorScheme.onSurface, HorizonPalette.dark.ink);

    final minBtnSize = light.elevatedButtonTheme.style?.minimumSize?.resolve({});
    expect(minBtnSize, isNotNull);
    expect(minBtnSize!.height, greaterThanOrEqualTo(44));
    expect(
      light.elevatedButtonTheme.style?.tapTargetSize,
      MaterialTapTargetSize.padded,
    );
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
    expect(find.byKey(const Key('atelier_menu_button')), findsOneWidget);
    expect(find.byKey(const Key('atelier_chat_toggle_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('atelier_menu_button')));
    await tester.pumpAndSettle();
    expect(find.text('Navigation'), findsOneWidget);
    expect(find.byKey(const Key('nav_tab_2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_tab_2')));
    await tester.pumpAndSettle();
    expect(selected, 2);
  });

  testWidgets(
      'Apple HIG primitives (SegmentedControl, GroupedSection, SimpleMarkdown) pass 360x640 1.3x & reducedMotion',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var current = 'a';
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          textScaler: TextScaler.linear(1.3),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: buildHorizonTheme(),
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  HorizonSegmentedControl<String>(
                    selectedValue: current,
                    onChanged: (v) => setState(() => current = v),
                    segments: const [
                      HorizonSegment(itemKey: Key('seg_a'), value: 'a', label: 'Filières'),
                      HorizonSegment(itemKey: Key('seg_b'), value: 'b', label: 'Métiers'),
                      HorizonSegment(itemKey: Key('seg_c'), value: 'c', label: 'Écoles'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const HorizonGroupedSection(
                    title: 'Section Apple',
                    children: [
                      HorizonGroupedRow(
                        leadingIcon: Icons.school_outlined,
                        title: 'Université de N’Djamena',
                        subtitle: 'Public • Tchad',
                        showChevron: true,
                        showDivider: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const HorizonSimpleMarkdown(
                    data: '### Conseils post-Bac\n\n- **Maths** et *Physique*\n1. Préparer son dossier',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Conseils post-Bac'), findsOneWidget);
    await tester.tap(find.byKey(const Key('seg_b')));
    await tester.pumpAndSettle();
    expect(current, 'b');
  });
}
