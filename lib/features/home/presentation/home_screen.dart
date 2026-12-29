import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_grouped_list.dart';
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: HorizonColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                trailing: Text(
                  compatibilityLevel(program.matchScore),
                  style: const TextStyle(
                    color: HorizonColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pourquoi cette piste ressort pour toi',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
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
                          color: HorizonColors.textSecondary,
                          fontWeight: FontWeight.w600,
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
              const SizedBox(height: 8),
              const Text(
                compatibilityMethodNote,
                style: TextStyle(
                  color: HorizonColors.textMuted,
                  fontSize: 12.5,
                  height: 1.4,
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
        // 1. Top Navigation Row (sobre, sans boîte ni gradient)
        Row(
          children: [
            Image.asset(
              'assets/images/icon_tchadelan.png',
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'TchadElan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: HorizonColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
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
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: HorizonColors.surfaceContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _initials(data),
                    style: const TextStyle(
                      color: HorizonColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // 2. Large Editorial Greeting & Context Line
        Text(
          greeting,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineSmall?.copyWith(fontSize: 28),
        ),
        const SizedBox(height: 4),
        Text(
          '${_gradeLabel(profile.gradeLevel)} · $seriesLabel · ${_mobilityLabel(profile.mobilityPreference)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),

        // 3. Orientation Tools (Apple Inset Grouped Section)
        HorizonGroupedSection(
          title: 'Outils d’orientation',
          children: [
            HorizonGroupedRow(
              key: const Key('home_open_chat_button'),
              leadingIcon: CupertinoIcons.chat_bubble_2,
              title: 'Conseiller IA',
              subtitle: 'Réponses vérifiées (Tchad, Afrique, Europe)',
              showChevron: true,
              onTap: () => context.go('/chat'),
            ),
            HorizonGroupedRow(
              key: const Key('home_start_orientation_button'),
              leadingIcon: CupertinoIcons.compass,
              title: 'Test RIASEC',
              subtitle: topCodes.isNotEmpty
                  ? 'Profil actuel : ${topCodes.take(3).join(" · ")}'
                  : '18 questions · Classement neutre',
              showChevron: true,
              showDivider: false,
              onTap: () => context.push('/orientation/onboarding'),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 4. Profile Progress (Clean iOS Grouped Card)
        HorizonGroupedSection(
          title: 'Mon profil',
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.go('/profile');
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            CupertinoIcons.person_crop_circle,
                            size: 20,
                            color: HorizonColors.primary,
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'Profil scolaire',
                              style: TextStyle(
                                color: HorizonColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            '$pct %',
                            style: const TextStyle(
                              color: HorizonColors.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            CupertinoIcons.chevron_right,
                            size: 16,
                            color: Color(0xFFC7C7CC),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 3,
                          color: HorizonColors.surfaceLow,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: (pct / 100).clamp(0.06, 1.0),
                            child: Container(color: HorizonColors.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 5. Recommended Pathways (Clean Grouped List)
        if (programs.isNotEmpty)
          HorizonGroupedSection(
            title: 'Pistes recommandées',
            trailing: GestureDetector(
              onTap: () => context.go('/explore'),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(
                  'Voir tout',
                  style: TextStyle(
                    color: HorizonColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            children: [
              for (var i = 0; i < programs.length; i++)
                HorizonGroupedRow(
                  title: programs[i].title,
                  subtitle: programs[i].level.isNotEmpty
                      ? '${programs[i].level} · Voir la fiche'
                      : 'Voir la fiche',
                  trailing: Text(
                    compatibilityLevel(programs[i].matchScore),
                    style: const TextStyle(
                      color: HorizonColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  showChevron: true,
                  showDivider: i < programs.length - 1,
                  onTap: () => _openProgramSheet(context, programs[i]),
                ),
            ],
          )
        else
          HorizonGroupedSection(
            title: 'Pistes recommandées',
            children: [
              HorizonGroupedRow(
                leadingIcon: CupertinoIcons.list_bullet,
                title: 'Découvrir les filières compatibles',
                subtitle: 'Passe le test RIASEC ou explore l’annuaire.',
                showChevron: true,
                showDivider: false,
                onTap: () => context.go('/explore'),
              ),
            ],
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
          height: 36,
          decoration: BoxDecoration(
            color: HorizonColors.surfaceLow,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 84,
          decoration: BoxDecoration(
            color: HorizonColors.surface,
            borderRadius: BorderRadius.circular(12),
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
              const Icon(CupertinoIcons.wifi_slash, size: 36, color: HorizonColors.errorFg),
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
