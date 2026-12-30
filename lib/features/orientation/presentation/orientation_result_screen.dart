import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/utils/horizon_formatters.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';
import '../domain/orientation_models.dart';

class OrientationResultScreen extends StatelessWidget {
  const OrientationResultScreen({super.key, required this.result});

  final OrientationSessionResult result;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final topCodesLabel = result.topCodes.isNotEmpty
        ? result.topCodes.join(' · ')
        : result.topProfiles.map((pr) => pr.code).join(' · ');
    final maxScore = result.topProfiles.isNotEmpty
        ? result.topProfiles
            .map((pr) => pr.score)
            .reduce((a, b) => a > b ? a : b)
            .clamp(1, 1000)
        : 100;

    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(title: const Text('Tes résultats d’orientation')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            HorizonCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HorizonStatusBadge(
                    label: 'Classement 100 % neutre',
                    kind: HorizonStatusKind.validated,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ton profil dominant',
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (topCodesLabel.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      topCodesLabel,
                      style: atelierSerif(
                        color: p.ink,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    'Aucune école ne paie pour apparaître ici. Ces pistes sont basées '
                    'uniquement sur tes réponses et ton profil scolaire.',
                    style: TextStyle(color: p.muted, fontSize: 13.5, height: 1.45),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.surfaceSubtle,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.line, width: 1),
                    ),
                    child: Text(
                      compatibilityMethodNote,
                      style: TextStyle(color: p.muted, fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (result.topProfiles.isNotEmpty) ...[
              const HorizonIndexTag(index: '01', label: 'DIMENSIONS DOMINANTES'),
              const SizedBox(height: 10),
              for (var i = 0; i < result.topProfiles.length; i++) ...[
                HorizonCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${result.topProfiles[i].code} — ${result.topProfiles[i].label}',
                              style: atelierSerif(
                                color: p.ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${result.topProfiles[i].score} pts',
                            style: TextStyle(
                              color: p.cobalt,
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        result.topProfiles[i].description,
                        style: TextStyle(color: p.muted, fontSize: 13, height: 1.38),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: Container(
                          height: 4,
                          color: p.line,
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor:
                                (result.topProfiles[i].score / maxScore).clamp(0.08, 1.0),
                            child: Container(
                              color: i == 0 ? p.cobalt : p.sage,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 10),
            ],
            const HorizonIndexTag(index: '02', label: 'FILIÈRES SUGGÉRÉES POUR TOI'),
            const SizedBox(height: 10),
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
              for (var i = 0; i < result.recommendedPrograms.length; i++) ...[
                HorizonCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            (i + 1).toString().padLeft(2, '0'),
                            style: atelierSerif(
                              color: p.cobalt,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const Spacer(),
                          HorizonStatusBadge(
                            label: compatibilityLevel(
                              result.recommendedPrograms[i].matchScore,
                            ),
                            kind: result.recommendedPrograms[i].matchScore >= 75
                                ? HorizonStatusKind.eligible
                                : HorizonStatusKind.validated,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        result.recommendedPrograms[i].title,
                        style: atelierSerif(
                          color: p.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (result.recommendedPrograms[i].level.isNotEmpty)
                            result.recommendedPrograms[i].level,
                          ...result.recommendedPrograms[i].reasons,
                        ].join(' · '),
                        style: TextStyle(color: p.muted, fontSize: 13, height: 1.38),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 14),
            HorizonPressable(
              haptic: HorizonHapticKind.light,
              onTap: () => context.go('/chat'),
              child: ElevatedButton(
                onPressed: () => context.go('/chat'),
                child: const Text(
                  'Poser une question au Conseiller IA',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Retour à l’accueil'),
            ),
          ],
        ),
      ),
    );
  }
}
