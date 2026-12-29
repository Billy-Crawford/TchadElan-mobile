import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_grouped_list.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../domain/orientation_models.dart';

class OrientationResultScreen extends StatelessWidget {
  const OrientationResultScreen({super.key, required this.result});

  final OrientationSessionResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final topCodesLabel = result.topCodes.isNotEmpty
        ? result.topCodes.join(' · ')
        : result.topProfiles.map((p) => p.code).join(' · ');

    return Scaffold(
      backgroundColor: HorizonColors.canvas,
      appBar: AppBar(title: const Text('Tes résultats d’orientation')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            HorizonCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Classement 100 % neutre',
                    style: TextStyle(
                      color: HorizonColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Ton profil dominant',
                    style: TextStyle(
                      color: HorizonColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (topCodesLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      topCodesLabel,
                      style: const TextStyle(
                        color: HorizonColors.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  const Text(
                    'Aucune école ne paie pour apparaître ici. Ces pistes sont basées '
                    'uniquement sur tes réponses et ton profil scolaire.',
                    style: TextStyle(
                      color: HorizonColors.textSecondary,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    compatibilityMethodNote,
                    style: TextStyle(
                      color: HorizonColors.textMuted,
                      fontSize: 12.5,
                      height: 1.4,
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
                      title: '${result.topProfiles[i].code} — ${result.topProfiles[i].label}',
                      subtitle: result.topProfiles[i].description,
                      trailing: Text(
                        '${result.topProfiles[i].score} pts',
                        style: const TextStyle(
                          color: HorizonColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      showDivider: i < result.topProfiles.length - 1,
                    ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            if (result.recommendedPrograms.isEmpty)
              HorizonCard(
                child: Text(
                  'Aucune filière publiée ne correspond encore aux critères actuels. '
                  'Pose ta question au Conseiller IA pour explorer les pistes.',
                  style: textTheme.bodyMedium,
                ),
              )
            else
              HorizonGroupedSection(
                title: 'Filières suggérées pour toi',
                children: [
                  for (var i = 0; i < result.recommendedPrograms.length; i++)
                    HorizonGroupedRow(
                      title: result.recommendedPrograms[i].title,
                      subtitle: [
                        if (result.recommendedPrograms[i].level.isNotEmpty)
                          result.recommendedPrograms[i].level,
                        ...result.recommendedPrograms[i].reasons,
                      ].join(' · '),
                      trailing: Text(
                        compatibilityLevel(result.recommendedPrograms[i].matchScore),
                        style: const TextStyle(
                          color: HorizonColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      showDivider: i < result.recommendedPrograms.length - 1,
                    ),
                ],
              ),
            const SizedBox(height: 20),
            HorizonPressable(
              haptic: HorizonHapticKind.light,
              onTap: () => context.go('/chat'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go('/chat'),
                    child: const Text(
                      'Poser une question au Conseiller IA',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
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
