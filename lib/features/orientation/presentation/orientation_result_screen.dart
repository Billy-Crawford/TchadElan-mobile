import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../domain/orientation_models.dart';

class OrientationResultScreen extends StatelessWidget {
  const OrientationResultScreen({super.key, required this.result});

  final OrientationSessionResult result;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Tes résultats d’orientation')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: HorizonStatusBadge(
                label: 'Classement 100 % neutre',
                kind: HorizonStatusKind.eligible,
              ),
            ),
            const SizedBox(height: 12),
            Text('Ton profil dominant', style: textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              'Aucune école ne paie pour apparaître ici. Ces pistes sont basées '
              'uniquement sur tes réponses et ton profil scolaire.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            for (final profile in result.topProfiles) ...[
              HorizonCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: HorizonColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        profile.code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  profile.label,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              Text(
                                '${profile.score} pts',
                                style: const TextStyle(
                                  color: HorizonColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                          if (profile.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(profile.description, style: textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
            Text('Filières suggérées pour toi', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            if (result.recommendedPrograms.isEmpty)
              HorizonCard(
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
                              color: HorizonColors.infoBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${program.matchScore} %',
                              style: const TextStyle(
                                color: HorizonColors.infoFg,
                                fontWeight: FontWeight.w700,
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
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Text(
                              '• $reason',
                              style: textTheme.bodyMedium,
                            ),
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
                      backgroundColor: HorizonColors.amber,
                      foregroundColor: HorizonColors.textPrimary,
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
              constraints: const BoxConstraints(minHeight: 48),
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
