import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/horizon_theme.dart';
import 'core/theme/theme_mode_provider.dart';

class TchadElanApp extends ConsumerWidget {
  const TchadElanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'TchadElan',
      debugShowCheckedModeBanner: false,
      theme: buildHorizonLightTheme(),
      darkTheme: buildHorizonDarkTheme(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
