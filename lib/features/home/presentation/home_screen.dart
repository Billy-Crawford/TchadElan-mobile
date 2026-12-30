import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../../orientation/domain/orientation_models.dart';
import '../data/dashboard_provider.dart';
import '../domain/dashboard_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(dashboardDataProvider);
    final p = context.palette;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: asyncData.when(
          loading: () => const _DashboardSkeleton(),
          error: (err, _) => _DashboardErrorState(
            message: err is ApiException
                ? err.message
                : 'Impossible de charger ton tableau de bord.',
            onRetry: () => ref.invalidate(dashboardDataProvider),
          ),
          data: (data) => RefreshIndicator(
            color: p.cobalt,
            onRefresh: () async {
              ref.invalidate(dashboardDataProvider);
              await ref.read(dashboardDataProvider.future);
            },
            child: _DashboardContent(data: data),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.data});

  final DashboardData data;

  String _gradeLabel(String code) {
    if (code.trim().isEmpty) return 'Lycéen';
    return formatGradeLevel(code);
  }

  String _mobilityLabel(String code) {
    return switch (code) {
      'tchad_only' => 'Tchad',
      'africa' => 'Tchad & Afrique',
      'europe' => 'Europe',
      _ => 'Tchad, Afrique & Europe',
    };
  }

  void _openProgramSheet(BuildContext context, RecommendedProgram program) {
    HapticFeedback.selectionClick();
    final p = context.palette;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        final mp = ctx.palette;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HorizonSheetHeader(
                  title: program.title,
                  subtitle: program.level.isNotEmpty ? program.level : null,
                  trailing: HorizonStatusBadge(
                    label: compatibilityLevel(program.matchScore),
                    kind: program.matchScore >= 75
                        ? HorizonStatusKind.eligible
                        : HorizonStatusKind.validated,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Pourquoi cette piste ressort pour toi',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                    color: mp.ink,
                  ),
                ),
                const SizedBox(height: 8),
                for (final reason in program.reasons)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '— ',
                          style: TextStyle(
                            color: mp.cobalt,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            reason,
                            style: TextStyle(
                              color: mp.muted,
                              fontSize: 13.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: mp.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: mp.line, width: 1),
                  ),
                  child: Text(
                    compatibilityMethodNote,
                    style: TextStyle(
                      color: mp.muted,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.go('/chat');
                  },
                  child: const Text('Demander au Conseiller IA'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final firstName = (data.user?.firstName ?? '').trim();
    final greeting = firstName.isEmpty ? 'Bonjour' : 'Bonjour $firstName';
    final profile = data.profile;
    final pct = profile.completionPercentage.clamp(0, 100);
    final seriesLabel =
        profile.series.isNotEmpty ? 'Série ${profile.series}' : 'Série à préciser';
    final programs =
        data.latestSession?.recommendedPrograms ?? const <RecommendedProgram>[];
    final topCodes = data.latestSession?.topCodes ?? const <String>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        // 1. En-tête Atelier sobre (wordmark serif + classe/profil)
        Row(
          children: [
            Image.asset(
              'assets/images/icon_tchadelan.png',
              width: 22,
              height: 22,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'TchadElan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: atelierSerif(
                  color: p.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Semantics(
              label: 'Ouvrir mon profil',
              button: true,
              child: HorizonPressable(
                haptic: HorizonHapticKind.selection,
                onTap: () => context.go('/profile'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.line, width: 1),
                  ),
                  child: Text(
                    '${_gradeLabel(profile.gradeLevel)}${profile.series.isNotEmpty ? " ${profile.series}" : ""}',
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 2. Titre éditorial Serif
        Text(
          greeting,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: atelierSerif(
            color: p.ink,
            fontSize: 27,
            fontWeight: FontWeight.w700,
            height: 1.18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Construisons ton avenir · $seriesLabel · ${_mobilityLabel(profile.mobilityPreference)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: p.muted,
            fontSize: 13.5,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),

        // 3. Carte "TON CARNET" (progression + RIASEC + accès direct)
        HorizonCard(
          padding: const EdgeInsets.all(16),
          borderRadius: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'TON CARNET',
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => context.go('/profile'),
                    borderRadius: BorderRadius.circular(8),
                    child: Text(
                      '$pct %',
                      style: atelierSerif(
                        color: p.cobalt,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (pct / 100).clamp(0.05, 1.0),
                  minHeight: 5,
                  backgroundColor: p.line,
                  color: p.cobalt,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      topCodes.isNotEmpty
                          ? 'Profil RIASEC : ${topCodes.take(3).join(" · ")}'
                          : 'Test RIASEC : 18 questions neutres',
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    key: const Key('home_start_orientation_button'),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context.push('/orientation/onboarding');
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Text(
                        topCodes.isNotEmpty ? 'Refaire →' : 'Commencer →',
                        style: TextStyle(
                          color: p.cobalt,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 1, color: p.line),
              const SizedBox(height: 10),
              InkWell(
                key: const Key('home_open_chat_button'),
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.go('/chat');
                },
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.chat_bubble_2,
                      size: 16,
                      color: p.sage,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Poser une question au Conseiller IA',
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.north_east_rounded, size: 15, color: p.muted),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 4. Liste éditoriale "PISTES RETENUES POUR TOI"
        Row(
          children: [
            Expanded(
              child: Text(
                'PISTES RETENUES POUR TOI',
                style: TextStyle(
                  color: p.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                ),
              ),
            ),
            InkWell(
              onTap: () => context.go('/explore'),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'Annuaire ↗',
                  style: TextStyle(
                    color: p.cobalt,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (programs.isNotEmpty) ...[
          for (var i = 0; i < programs.length; i++)
            _AtelierPathwayRow(
              program: programs[i],
              accentColor: i == 0
                  ? p.sage
                  : i == 1
                      ? p.cobalt
                      : p.ochre,
              onTap: () => _openProgramSheet(context, programs[i]),
            ),
        ] else
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.line, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aucune piste calculée pour le moment',
                  style: atelierSerif(
                    color: p.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Passe le test RIASEC en 3 minutes ou explore nos fiches vérifiées.',
                  style: TextStyle(
                    color: p.muted,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.go('/explore'),
                  child: const Text('Explorer les débouchés'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AtelierPathwayRow extends StatelessWidget {
  const _AtelierPathwayRow({
    required this.program,
    required this.accentColor,
    required this.onTap,
  });

  final RecommendedProgram program;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final meta = <String>[
      if (program.level.isNotEmpty) program.level,
      if (program.reasons.isNotEmpty) program.reasons.first,
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.line, width: 1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    compatibilityLevel(program.matchScore),
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    program.title,
                    style: atelierSerif(
                      color: p.ink,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12.5,
                        height: 1.38,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon(Icons.north_east_rounded, size: 16, color: p.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          height: 30,
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          height: 132,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          height: 82,
          decoration: BoxDecoration(
            color: p.surfaceSubtle,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ],
    );
  }
}

class _DashboardErrorState extends StatelessWidget {
  const _DashboardErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: HorizonCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.wifi_slash, size: 32, color: p.errorFg),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onRetry,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
