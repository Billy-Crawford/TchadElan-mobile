import 'package:flutter/material.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_status_badge.dart';

/// Écran d'accueil Auth (préparé pour le branchement API complet en V1-MOB-02).
class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const HorizonStatusBadge(
                label: '100 % gratuit • Orientation neutre',
                kind: HorizonStatusKind.eligible,
              ),
              const SizedBox(height: 16),
              Text(
                'TchadElan',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 30,
                      color: HorizonColors.primary,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choisis ta filière après le Bac avec des fiches vérifiées '
                'pour le Tchad, l’Afrique et l’Europe.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              const HorizonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inclus pour chaque lycéen',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: HorizonColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Test d’orientation adapté au Tchad\n'
                      '• Conseiller IA avec sources vérifiées\n'
                      '• Fiches filières consultables hors ligne',
                      style: TextStyle(color: HorizonColors.textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: HorizonColors.infoBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Socle V1-MOB-01 prêt — Connexion & inscription (V1-MOB-02) en prochaine étape.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: HorizonColors.infoFg,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
