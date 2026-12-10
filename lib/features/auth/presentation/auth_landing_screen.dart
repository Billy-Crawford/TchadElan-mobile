import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/horizon_colors.dart';
import '../../../core/widgets/horizon_grouped_list.dart';
import '../../../core/widgets/horizon_pressable.dart';
import '../../../core/widgets/horizon_status_badge.dart';

/// Écran d'accueil Auth TchadÉlan v3.0 — Éditorial Apple HIG (100 % gratuit & neutre).
class AuthLandingScreen extends StatelessWidget {
  const AuthLandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: HorizonColors.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 36).clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            decoration: ShapeDecoration(
                              color: HorizonColors.surface,
                              shape: ContinuousRectangleBorder(
                                borderRadius: BorderRadius.circular(40),
                                side: const BorderSide(color: HorizonColors.cardBorder),
                              ),
                              shadows: const [
                                BoxShadow(
                                  color: Color(0x0B0B1F44),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo_tchadelan.png',
                              height: 96,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Center(
                          child: HorizonStatusBadge(
                            label: '100 % gratuit • Orientation neutre',
                            kind: HorizonStatusKind.eligible,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Ton avenir après le Bac, éclairé.',
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall?.copyWith(fontSize: 27),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'TchadElan t’aide à choisir ta filière avec des fiches '
                          'vérifiées au Tchad, en Afrique et en Europe.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: HorizonColors.textSecondary,
                            fontSize: 14.5,
                            height: 1.48,
                          ),
                        ),
                        const SizedBox(height: 22),
                        const HorizonGroupedSection(
                          title: 'Ton compagnon d’orientation',
                          children: [
                            HorizonGroupedRow(
                              leadingIcon: Icons.quiz_rounded,
                              iconBg: HorizonColors.primaryFixed,
                              iconColor: HorizonColors.primary,
                              title: 'Test RIASEC 18 questions adapté au Tchad',
                              subtitle: 'Profil d’intérêts et pistes de filières neutres',
                            ),
                            HorizonGroupedRow(
                              leadingIcon: Icons.auto_awesome_rounded,
                              iconBg: HorizonColors.amberSoft,
                              iconColor: HorizonColors.warningFg,
                              title: 'Conseiller IA strict avec sources citées',
                              subtitle: 'Zéro invention, zéro donnée personnelle envoyée',
                            ),
                            HorizonGroupedRow(
                              leadingIcon: Icons.offline_pin_rounded,
                              iconBg: HorizonColors.successBg,
                              iconColor: HorizonColors.successFg,
                              title: 'Fiches filières et écoles consultables hors ligne',
                              subtitle: 'Accessible même sans connexion Internet',
                              showDivider: false,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HorizonPressable(
                          haptic: HorizonHapticKind.light,
                          onTap: () => context.push('/auth/register'),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 54),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => context.push('/auth/register'),
                                child: const Text('Créer mon compte élève'),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 50),
                          child: SizedBox(
                            width: double.infinity,
                            child: TextButton(
                              style: TextButton.styleFrom(
                                backgroundColor: HorizonColors.surfaceLow,
                                foregroundColor: HorizonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () => context.push('/auth/login'),
                              child: const Text('J’ai déjà un compte'),
                            ),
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
