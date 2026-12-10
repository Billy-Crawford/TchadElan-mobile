import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_grouped_list.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../domain/orientation_models.dart';

class OrientationResultScreen extends StatelessWidget {
  const OrientationResultScreen({super.key, required this.result});

  final OrientationSessionResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final topCodesLabel = result.topCodes.isNotEmpty
        ? result.topCodes.join(' • ')
        : result.topProfiles.map((p) => p.code).join(' • ');

    return Scaffold(
      appBar: AppBar(title: const Text('Tes résultats d’orientation')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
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
                    color: Color(0x1E0B1F44),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HorizonStatusBadge(
                    label: 'Classement 100 % neutre',
                    kind: HorizonStatusKind.eligible,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ton profil dominant',
                    style: TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (topCodesLabel.isNotEmpty)
                    Text(
                      topCodesLabel,
                      style: const TextStyle(
                        color: HorizonColors.amberGlow,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aucune école ne paie pour apparaître ici. Ces pistes sont basées '
                    'uniquement sur tes réponses et ton profil scolaire.',
                    style: TextStyle(
                      color: Color(0xFFE2E8F0),
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (result.topProfiles.isNotEmpty) ...[
              HorizonGroupedSection(
                title: 'Dimensions dominantes',
                children: [
                  for (var i = 0; i < result.topProfiles.length; i++)
                    HorizonGroupedRow(
                      leadingIcon: Icons.bolt_rounded,
                      iconBg: HorizonColors.amberSoft,
                      iconColor: HorizonColors.warningFg,
                      title: '${result.topProfiles[i].code} — ${result.topProfiles[i].label}',
                      subtitle: result.topProfiles[i].description,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: HorizonColors.primaryFixed,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${result.topProfiles[i].score} pts',
                          style: const TextStyle(
                            color: HorizonColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      showDivider: i < result.topProfiles.length - 1,
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'FILIÈRES SUGGÉRÉES POUR TOI',
                style: textTheme.labelMedium?.copyWith(
                  color: HorizonColors.textMuted,
                  fontSize: 11.5,
                  letterSpacing: 0.7,
                ),
              ),
            ),
            if (result.recommendedPrograms.isEmpty)
              HorizonCard(
                tonal: true,
                child: Text(
                  'Aucune filière publiée ne correspond encore aux critères actuels. '
                  'Pose ta question au Conseiller IA pour explorer les pistes.',
                  style: textTheme.bodyMedium,
                ),
              )
            else
              for (final program in result.recommendedPrograms) ...[
                HorizonCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(program.title, style: textTheme.titleMedium),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: HorizonColors.amberSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${program.matchScore} %',
                              style: const TextStyle(
                                color: HorizonColors.warningFg,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (program.level.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          program.level,
                          style: const TextStyle(
                            color: HorizonColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (program.reasons.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        for (final reason in program.reasons)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Text('• $reason', style: textTheme.bodyMedium),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 16),
            HorizonPressable(
              haptic: HorizonHapticKind.light,
              onTap: () => context.go('/chat'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HorizonColors.amberGlow,
                      foregroundColor: HorizonColors.primaryDeep,
                    ),
                    onPressed: () => context.go('/chat'),
                    child: const Text(
                      'Poser une question au Conseiller IA',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Retour à l’accueil'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
