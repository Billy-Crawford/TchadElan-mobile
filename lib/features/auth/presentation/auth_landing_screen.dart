import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_card.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';

/// Écran d'accueil Auth façon Apple HIG (N'Djamena Horizon, 100 % gratuit & neutre).
class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 56,
                          height: 56,
                          decoration: ShapeDecoration(
                            color: HorizonColors.primary,
                            shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const HorizonStatusBadge(
                          label: '100 % gratuit • Orientation neutre',
                          kind: HorizonStatusKind.eligible,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'TchadElan',
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 30,
                            color: HorizonColors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Choisis ta filière après le Bac avec des fiches vérifiées '
                          'pour le Tchad, l’Afrique et l’Europe.',
                          style: textTheme.bodyLarge,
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
                              _FeatureLine(
                                icon: Icons.quiz_outlined,
                                text: 'Test d’orientation RIASEC adapté au Tchad',
                              ),
                              SizedBox(height: 8),
                              _FeatureLine(
                                icon: Icons.auto_awesome_outlined,
                                text: 'Conseiller IA strict avec sources vérifiées',
                              ),
                              SizedBox(height: 8),
                              _FeatureLine(
                                icon: Icons.offline_pin_outlined,
                                text: 'Fiches filières consultables hors ligne',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HorizonPressable(
                          haptic: HorizonHapticKind.light,
                          onTap: () => context.push('/auth/login'),
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () => context.push('/auth/login'),
                              child: const Text('Se connecter'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        HorizonPressable(
                          haptic: HorizonHapticKind.selection,
                          onTap: () => context.push('/auth/register'),
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: HorizonColors.amber,
                                foregroundColor: HorizonColors.textPrimary,
                              ),
                              onPressed: () => context.push('/auth/register'),
                              child: const Text('Créer mon compte élève'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: () => context.push('/auth/verify-email'),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              foregroundColor: HorizonColors.primary,
                            ),
                            child: const Text('J’ai déjà un code d’activation'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: HorizonColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: HorizonColors.textSecondary, height: 1.4),
          ),
        ),
      ],
    );
  }
}
