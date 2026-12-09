import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/horizon_theme.dart';

class TchadElanApp extends ConsumerWidget {
  const TchadElanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'TchadElan',
      debugShowCheckedModeBanner: false,
      theme: buildHorizonTheme(),
      routerConfig: router,
    );
  }
}
