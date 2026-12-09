import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TchadElan — Accueil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: HorizonStatusBadge(
              label: 'Parcours Lycéen V1',
              kind: HorizonStatusKind.validated,
            ),
          ),
          const SizedBox(height: 16),
          HorizonCard(
            highlightBorder: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Découvre les filières qui te correspondent',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Réponds à 18 questions rapides pour obtenir des recommandations '
                  'neutres adaptées à ta série et ton budget.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                HorizonPressable(
                  haptic: HorizonHapticKind.light,
                  onTap: () => context.push('/orientation/onboarding'),
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      key: const Key('home_start_orientation_button'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HorizonColors.amber,
                        foregroundColor: HorizonColors.textPrimary,
                      ),
                      onPressed: () => context.push('/orientation/onboarding'),
                      child: const Text('Lancer mon test d’orientation'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          HorizonCard(
            onTap: () => context.go('/chat'),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: HorizonColors.infoBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: HorizonColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conseiller IA TchadElan',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Réponses sourcées avec date de vérification.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: HorizonColors.textMuted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
