import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../../orientation/domain/orientation_models.dart';
import '../data/dashboard_provider.dart';
import '../domain/dashboard_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(dashboardDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: HorizonColors.surface,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: HorizonColors.cardBorder),
              ),
              child: Image.asset(
                'assets/images/icon_tchadelan.png',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'TchadElan',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualiser',
            onPressed: () => ref.invalidate(dashboardDataProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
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
            color: HorizonColors.primary,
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

  String _initials(DashboardData d) {
    final first = d.user?.firstName.trim() ?? '';
    final last = d.user?.lastName.trim() ?? '';
    final a = first.isNotEmpty ? first[0].toUpperCase() : '';
    final b = last.isNotEmpty ? last[0].toUpperCase() : '';
    final res = '$a$b';
    return res.isEmpty ? 'TE' : res;
  }

  String _gradeLabel(String code) {
    return switch (code) {
      'seconde' => 'Seconde',
      'premiere' => 'Première',
      'terminale' => 'Terminale',
      _ => 'Lycéen',
    };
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HorizonColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      program.title,
                      style: Theme.of(ctx).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: HorizonColors.primaryFixed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${program.matchScore} % Match',
                      style: const TextStyle(
                        color: HorizonColors.primaryDeep,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              if (program.level.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  program.level,
                  style: const TextStyle(
                    color: HorizonColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Text(
                'Pourquoi cette piste ressort pour toi',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: HorizonColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              for (final reason in program.reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• $reason',
                    style: const TextStyle(color: HorizonColors.textSecondary),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final firstName = (data.user?.firstName ?? '').trim();
    final greeting = firstName.isEmpty ? 'Salut' : 'Salut $firstName';
    final profile = data.profile;
    final pct = profile.completionPercentage.clamp(0, 100);
    final schoolSub = [
      if (profile.schoolName.isNotEmpty) profile.schoolName,
      if (profile.city.isNotEmpty) profile.city,
    ].join(' • ');
    final seriesLabel =
        profile.series.isNotEmpty ? 'Série ${profile.series}' : 'Série à préciser';
    final programs = data.latestSession?.recommendedPrograms ?? const <RecommendedProgram>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // 1. Contextual Hero Greeting
        Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    gradient: const LinearGradient(
                      colors: [HorizonColors.primaryDeep, HorizonColors.primary],
                    ),
                    shape: ContinuousRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: Text(
                    _initials(data),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -1,
                  right: -1,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: HorizonColors.emeraldBright,
                      shape: BoxShape.circle,
                      border: Border.all(color: HorizonColors.canvas, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$greeting 👋',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(fontSize: 18),
                  ),
                  if (schoolSub.isNotEmpty)
                    Text(
                      schoolSub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                    ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: HorizonColors.primaryFixed,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${_gradeLabel(profile.gradeLevel)} • $seriesLabel',
                          style: const TextStyle(
                            color: HorizonColors.primaryDeep,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 2. Profile Progression Card (dual-color Stitch bar)
        HorizonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: HorizonColors.amberSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.verified_rounded,
                      size: 19,
                      color: HorizonColors.warningFg,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'STATUT PROFIL',
                          style: TextStyle(
                            color: HorizonColors.warningFg,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                        Text(
                          'Complété à $pct %',
                          style: textTheme.titleMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/orientation/onboarding'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: HorizonColors.primary,
                    ),
                    child: const Text('Compléter →'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 10,
                  color: HorizonColors.surfaceHigh,
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (pct / 100).clamp(0.06, 1.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            HorizonColors.primary,
                            HorizonColors.amberGlow,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  HorizonStatusBadge(
                    label: _mobilityLabel(profile.mobilityPreference),
                    kind: HorizonStatusKind.validated,
                  ),
                  HorizonStatusBadge(
                    label: data.sessionsCount > 0
                        ? '${data.sessionsCount} test(s) RIASEC'
                        : 'Test RIASEC à faire',
                    kind: data.sessionsCount > 0
                        ? HorizonStatusKind.eligible
                        : HorizonStatusKind.pending,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Featured AI Counselor Card (Stitch Atmospheric Navy Gradient)
        Container(
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                HorizonColors.primaryDeep,
                HorizonColors.primary,
                Color(0xFF264191),
              ],
            ),
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.circular(36),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x2E00236F),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: -28,
                right: -28,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: HorizonColors.amberGlow.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 3.5,
                                backgroundColor: HorizonColors.amberGlow,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'RAG Certifié Tchad • 24/7',
                                style: TextStyle(
                                  color: HorizonColors.amberSoft,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: HorizonColors.amberSoft,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Quel métier correspond à ton profil ?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pose tes questions sur les filières, débouchés et coûts au Tchad, '
                      'en Afrique et en Europe.',
                      style: TextStyle(
                        color: Color(0xFFDCE9FF),
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    HorizonPressable(
                      haptic: HorizonHapticKind.light,
                      onTap: () => context.go('/chat'),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            key: const Key('home_open_chat_button'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: HorizonColors.surface,
                              foregroundColor: HorizonColors.primaryDeep,
                            ),
                            onPressed: () => context.go('/chat'),
                            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                            label: const Text('Lancer le Chat d’orientation'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 4. Recommended Pathways Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PARCOURS ADAPTÉS',
                    style: TextStyle(
                      color: HorizonColors.warningFg,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text('Filières recommandées', style: textTheme.titleMedium),
                ],
              ),
            ),
            TextButton(
              onPressed: () => context.go('/explore'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: const Text('Voir tout'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (programs.isNotEmpty) ...[
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: programs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final program = programs[index];
                return SizedBox(
                  width: 260,
                  child: HorizonCard(
                    onTap: () => _openProgramSheet(context, program),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: HorizonColors.primaryDeep,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${program.matchScore} % Match',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            if (program.matchedRiasec.isNotEmpty)
                              Text(
                                program.matchedRiasec.join(' • '),
                                style: const TextStyle(
                                  color: HorizonColors.primary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          program.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        if (program.level.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            program.level,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                          ),
                        ],
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: HorizonColors.surfaceLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  'Voir les raisons',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: HorizonColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: HorizonColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 5. Launch / Retake RIASEC Test Callout Card
        HorizonCard(
          tonal: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                programs.isEmpty
                    ? 'Découvre les filières qui te correspondent'
                    : 'Affiner ton profil d’orientation',
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                programs.isEmpty
                    ? 'Réponds aux 18 questions RIASEC pour obtenir un classement neutre adapté au Tchad.'
                    : 'Tu peux mettre à jour tes matières ou repasser le test RIASEC à tout moment.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              HorizonPressable(
                haptic: HorizonHapticKind.light,
                onTap: () => context.push('/orientation/onboarding'),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      key: const Key('home_start_orientation_button'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HorizonColors.amberGlow,
                        foregroundColor: HorizonColors.textPrimary,
                      ),
                      onPressed: () => context.push('/orientation/onboarding'),
                      child: Text(
                        programs.isEmpty
                            ? 'Lancer mon test d’orientation'
                            : 'Refaire mon test d’orientation',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          height: 64,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceLow,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 130,
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 190,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceHigh,
            borderRadius: BorderRadius.circular(22),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: HorizonCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 40, color: HorizonColors.errorFg),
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
