import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_sheet_header.dart';
import '../../orientation/domain/orientation_models.dart';
import '../data/dashboard_provider.dart';
import '../domain/dashboard_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(dashboardDataProvider);

    return Scaffold(
      backgroundColor: HorizonColors.canvas,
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
      _ => 'Tchad • Afrique • Europe',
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
              HorizonSheetHeader(
                title: program.title,
                subtitle: program.level.isNotEmpty ? program.level : null,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: HorizonColors.amberSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${program.matchScore} % Match',
                    style: const TextStyle(
                      color: HorizonColors.warningFg,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pourquoi cette piste ressort pour toi',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: HorizonColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              for (final reason in program.reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(
                          color: HorizonColors.amberPressed,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          reason,
                          style: const TextStyle(
                            color: HorizonColors.textSecondary,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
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
    final greeting = firstName.isEmpty ? 'Bonjour' : 'Bonjour $firstName';
    final profile = data.profile;
    final pct = profile.completionPercentage.clamp(0, 100);
    final seriesLabel =
        profile.series.isNotEmpty ? 'Série ${profile.series}' : 'Série à préciser';
    final programs = data.latestSession?.recommendedPrograms ?? const <RecommendedProgram>[];
    final topCodes = data.latestSession?.topCodes ?? const <String>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        // 1. Bespoke Apple Brand Bar
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: HorizonColors.surface,
                borderRadius: BorderRadius.circular(10),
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
            const Expanded(
              child: Text(
                'TchadElan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: HorizonColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.35,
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
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: HorizonColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _initials(data),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 2. Large Editorial Greeting & Context Pill
        Text(
          greeting,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineSmall?.copyWith(fontSize: 27),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: HorizonColors.primaryFixed,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${_gradeLabel(profile.gradeLevel)} • $seriesLabel',
                style: const TextStyle(
                  color: HorizonColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: HorizonColors.surfaceLow,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                _mobilityLabel(profile.mobilityPreference),
                style: const TextStyle(
                  color: HorizonColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 3. Midnight Ink Spotlight Hero Card (AI Counselor)
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [HorizonColors.primaryDeep, HorizonColors.primary],
            ),
            shape: ContinuousRectangleBorder(
              borderRadius: BorderRadius.circular(40),
            ),
            shadows: const [
              BoxShadow(
                color: Color(0x240B1F44),
                blurRadius: 22,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: -36,
                right: -32,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        HorizonColors.amberGlow.withValues(alpha: 0.28),
                        HorizonColors.amberGlow.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: HorizonColors.emeraldBright,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Expanded(
                          child: Text(
                            'Sources vérifiées Tchad • Afrique • Europe',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: HorizonColors.amberSoft,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Conseiller IA TchadÉlan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pose tes questions sur les filières, bourses, coûts FCFA et '
                      'dossiers d’admission sans aucune invention.',
                      style: TextStyle(
                        color: Color(0xFFD5DFEF),
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    HorizonPressable(
                      haptic: HorizonHapticKind.light,
                      onTap: () => context.go('/chat'),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 50),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            key: const Key('home_open_chat_button'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: HorizonColors.amberGlow,
                              foregroundColor: HorizonColors.primaryDeep,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () => context.go('/chat'),
                            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                            label: const Text('Poser une question'),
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
        const SizedBox(height: 14),

        // 4. Symmetric 2-Column Apple Bento Grid
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: HorizonPressable(
                  haptic: HorizonHapticKind.selection,
                  onTap: () => context.go('/profile'),
                  child: HorizonCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: HorizonColors.primaryFixed,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.person_outline_rounded,
                                size: 18,
                                color: HorizonColors.primary,
                              ),
                            ),
                            Text(
                              '$pct %',
                              style: const TextStyle(
                                color: HorizonColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Profil scolaire',
                          style: TextStyle(
                            color: HorizonColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            height: 6,
                            color: HorizonColors.surfaceLow,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: (pct / 100).clamp(0.08, 1.0),
                              child: Container(color: HorizonColors.amberGlow),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Mettre à jour →',
                          style: TextStyle(
                            color: HorizonColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: HorizonPressable(
                  key: const Key('home_start_orientation_button'),
                  haptic: HorizonHapticKind.light,
                  onTap: () => context.push('/orientation/onboarding'),
                  child: HorizonCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: HorizonColors.amberSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.explore_outlined,
                                size: 18,
                                color: HorizonColors.warningFg,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: HorizonColors.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Test RIASEC',
                          style: TextStyle(
                            color: HorizonColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          topCodes.isNotEmpty
                              ? topCodes.take(3).join(' • ')
                              : '18 questions',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: HorizonColors.primary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          programs.isEmpty ? 'Lancer le test' : 'Refaire le test',
                          style: const TextStyle(
                            color: HorizonColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 5. Recommended Pathways Editorial Carousel
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text('Tes pistes recommandées', style: textTheme.titleMedium),
            ),
            TextButton(
              onPressed: () => context.go('/explore'),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: HorizonColors.primary,
              ),
              child: const Text('Voir tout'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (programs.isNotEmpty)
          SizedBox(
            height: 184,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: programs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final program = programs[index];
                return SizedBox(
                  width: 248,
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
                                color: HorizonColors.amberSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${program.matchScore} % Match',
                                style: const TextStyle(
                                  color: HorizonColors.warningFg,
                                  fontSize: 11.5,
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
                        const SizedBox(height: 12),
                        Text(
                          program.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        if (program.level.isNotEmpty)
                          Text(
                            program.level,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                          ),
                        const Spacer(),
                        const Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Voir la fiche',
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
                              size: 14,
                              color: HorizonColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        else
          HorizonCard(
            tonal: true,
            onTap: () => context.push('/orientation/onboarding'),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: HorizonColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.compass_calibration_outlined,
                    color: HorizonColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Découvre tes pistes sur mesure',
                        style: TextStyle(
                          color: HorizonColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Passe le test RIASEC en 3 minutes pour voir tes filières compatibles.',
                        style: TextStyle(
                          color: HorizonColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: HorizonColors.textMuted),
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
          height: 44,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceLow,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          height: 196,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceHigh,
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 132,
                decoration: BoxDecoration(
                  color: HorizonColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 132,
                decoration: BoxDecoration(
                  color: HorizonColors.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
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
